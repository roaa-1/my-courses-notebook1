import { serve } from "https://deno.land/std@0.168.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
};

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: corsHeaders });
  }

  try {
    const authHeader = req.headers.get("Authorization");
    if (!authHeader) {
      return new Response(JSON.stringify({ error: "Missing authorization header" }), {
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const supabaseClient = createClient(
      Deno.env.get("SUPABASE_URL") ?? "",
      Deno.env.get("SUPABASE_ANON_KEY") ?? "",
      { global: { headers: { Authorization: authHeader } } }
    );

    const { data: { user }, error: userError } = await supabaseClient.auth.getUser();
    if (userError || !user) {
      return new Response(JSON.stringify({ error: "Unauthorized" }), {
        status: 401,
        headers: { ...corsHeaders, "Content-Type": "application/json" },
      });
    }

    const { mode, question, courseId, entryId, action } = await req.json();

    let query = supabaseClient
      .from("notes")
      .select("id, course_id, title, content, category, event_date, created_at, courses(name, code)");

    if (mode === "summarize" && entryId) {
      query = query.eq("id", entryId);
    } else if (courseId) {
      query = query.eq("course_id", courseId);
    }

    const { data: entries, error: dbError } = await query.limit(40);
    if (dbError) throw dbError;

    let courseQuery = supabaseClient.from("courses").select("name, code, instructor, description");
    if (courseId) courseQuery = courseQuery.eq("id", courseId);
    const { data: courses, error: courseError } = await courseQuery;
    if (courseError) throw courseError;
    const courseText = (courses ?? [])
      .map((c: any) => `- ${c.name} (${c.code}) | Instructor: ${c.instructor} | ${c.description}`)
      .join("\n");

    if ((!entries || entries.length === 0) && (mode === "summarize" || !courses?.length)) {
      return new Response(
        JSON.stringify({
          answer: "لا توجد ملاحظات كافية في النطاق المحدد للإجابة على سؤالك.",
          source_ids: [],
        }),
        { headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const contextText = (entries ?? [])
      .map(
        (e: any) =>
          `[ID: ${e.id}] | Course: ${e.courses?.name ?? "Unknown"} (${e.courses?.code ?? ""}) | Category: ${e.category} | Title: ${e.title} | Date: ${e.event_date ?? "N/A"}\nContent: ${e.content}`
      )
      .join("\n\n---\n\n");

    const today = new Date().toLocaleDateString("en-CA", { timeZone: "Asia/Hebron" });
    const style = `Today's date is ${today}. Reply in a friendly, clear way, in the same language and dialect as the question. Start with the direct answer. For dates, write the day, the date and how many days are left. If several items match, list each on its own line with its course name. If the information is missing, say so briefly, mention any closely related information found in the notes, and suggest what the student can add (for a deadline: an Important Date entry). Never invent facts. Do not put note IDs inside the answer text.`;

    const prompt =
      mode === "summarize"
        ? `You are a helpful academic notebook assistant. ${action === "organize" ? "Reorganize the following note with short headings and bullet points, keeping all of its information." : "Summarize the following note briefly."} Use plain text and the same language as the note. Write only the new note text, without IDs or metadata. Do NOT invent new facts.\n\nNote:\n${contextText}\n\nReturn ONLY a JSON object like:\n{"answer": "your organized summary", "source_ids": ["${entries[0].id}"]}`
        : `You are an academic assistant for a student's course notebook. Answer the student's question using ONLY the provided courses and notes below. Course names may be asked about in Arabic or English. Always mention the course name when relevant. If the answer is not in the notes, say clearly that the available information is insufficient and do NOT invent dates or details. ${style}\n\nCourses:\n${courseText}\n\nNotes:\n${contextText}\n\nQuestion: ${question}\n\nReturn ONLY a JSON object like:\n{"answer": "your answer here", "source_ids": ["id1", "id2"]}`;

    const apiKey = Deno.env.get("GEMINI_API_KEY");
    // Try the main model, then a backup one if it is busy or out of quota.
    const models = ["gemini-3.5-flash-lite", "gemini-3.1-flash-lite"];
    const callGemini = (model: string) =>
      fetch(
        `https://generativelanguage.googleapis.com/v1beta/models/${model}:generateContent?key=${apiKey}`,
        {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({
            contents: [{ parts: [{ text: prompt }] }],
            generationConfig: { responseMimeType: "application/json" },
          }),
        }
      );

    let geminiRes = await callGemini(models[0]);
    if (geminiRes.status === 429 || geminiRes.status === 503) {
      console.error("Gemini", models[0], geminiRes.status, await geminiRes.text());
      await new Promise((resolve) => setTimeout(resolve, 2000));
      geminiRes = await callGemini(models[1]);
    }

    if (!geminiRes.ok) {
      console.error("Gemini error", geminiRes.status, await geminiRes.text());
      const friendlyMessage =
        geminiRes.status === 503 || geminiRes.status === 429
          ? "الخادم مشغول حالياً بسبب ضغط مؤقت، يرجى إعادة المحاولة بعد ثوانٍ قليلة."
          : "حدث خطأ أثناء الاتصال بخدمة الذكاء الاصطناعي، يرجى المحاولة مرة أخرى.";

      return new Response(
        JSON.stringify({
          answer: `${friendlyMessage} (${geminiRes.status})`,
          source_ids: [],
        }),
        { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } }
      );
    }

    const geminiData = await geminiRes.json();
    const rawText = geminiData?.candidates?.[0]?.content?.parts?.[0]?.text ?? "{}";
    const parsed = JSON.parse(rawText);

    return new Response(
      JSON.stringify({
        ok: typeof parsed.answer === "string" && parsed.answer.trim().length > 0,
        answer: parsed.answer ?? "تعذّر توليد إجابة.",
        source_ids: Array.isArray(parsed.source_ids) ? parsed.source_ids : [],
      }),
      { headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  } catch (err: any) {
    return new Response(
      JSON.stringify({
        answer: "حدث خطأ غير متوقع، يرجى المحاولة مرة أخرى.",
        source_ids: [],
      }),
      { status: 200, headers: { ...corsHeaders, "Content-Type": "application/json" } }
    );
  }
});