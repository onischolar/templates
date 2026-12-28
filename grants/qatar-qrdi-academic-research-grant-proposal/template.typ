#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let filled(x)=x not in (none,"",[],[ ],())
  let ar=str(get("lang",d:"en-QA")).starts-with("ar")
  let tr(e,a)=if ar{a}else{e}
  let face=("Arial",)+latin-sans
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let field(k)=if filled(get(k)){get(k)}else{[]}
  let title-en=if ar{field("title_en")}else{meta.title}
  let title-ar=if ar{meta.title}else{field("title_ar")}
  let resubmit=get("application",d:"new")=="resubmit"
  let lead=if not named{[]}else if filled(get("lead_pi")){get("lead_pi")}else if authors.len()>0{authors.first().name}else{[]}
  let addr(a)={
    let units=a.at("affiliation_list",default:())
    if units!=none and units.len()>0{
      units.map(u=>u.at("name",default:"")).filter(filled).join("; ")
    }else{a.at("affiliation",default:"")}
  }
  let residences=if filled(get("residency")){str(get("residency")).split("\n")}else{()}
  let participants=authors.enumerate().map(pair=>{
    let (i,a)=pair
    (a.name,addr(a),residences.at(i,default:""))
  })
  if named and filled(get("participants")){
    participants+=str(get("participants")).split("\n").filter(l=>l.trim()!="").map(l=>{
      let parts=l.split("|").map(p=>p.trim())
      (parts.at(0,default:""),parts.at(1,default:""),parts.at(2,default:""))
    })
  }
  if participants.len()==0{participants=(("","",""),)}
  show:oni-academic-defaults.with(continued:(i,last)=>if i>0{block(width:100%,{align(end,tr([Continued],[تابع]));v(4pt)})},repeat-caption:true)
  set document(title:if filled(meta.title){meta.title}else{tr([Academic Research Grant],[منحة البحوث الأكاديمية])},author:authors.map(a=>a.name))
  set text(font:face,lang:tr("en","ar"),size:11pt,top-edge:11pt,bottom-edge:0pt,fill:black)
  set par(leading:1.65pt,spacing:1.65pt,first-line-indent:0pt,justify:false)
  set page(paper:"a4",margin:(top:.8in,bottom:.8in,left:.5in,right:.5in),numbering:none,header:none,footer:none)
  set table(stroke:.45pt,inset:(x:5pt,top:11pt,bottom:11pt),align:start+top)
  show table.cell:set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt,justify:false)
  let cover-label(t)=text(size:10pt,weight:"bold",t)
  let cover-value(t,lang:none)=if lang!=none{text(lang:lang,t)}else{t}
  let span-value(t)=table.cell(colspan:3,t)
  align(center,text(weight:"bold",size:14pt,tr([ACADEMIC RESEARCH GRANT],[منحة البحوث الأكاديمية])))
  v(43pt)
  table(columns:(.30fr,.235fr,.235fr,.23fr),rows:auto,fill:none,
    cover-label(tr([ARG ID],[رقم المشروع المستخدم في النظام #linebreak() (ARG ID)])),span-value(field("arg_id")),
    cover-label(tr([Project title in English],[عنوان المشروع باللغة الإنجليزية])),span-value(cover-value(title-en,lang:"en")),
    cover-label(tr([Project title in Arabic (optional)],[عنوان المشروع باللغة العربية])),span-value(cover-value(title-ar,lang:"ar")),
    cover-label(tr([Type of Application],[نوع الطلب])),span-value([
      #if resubmit{[○]}else{[●]} #tr([New],[جديد])
      #linebreak()
      #if resubmit{[●]}else{[○]} #tr([Resubmission],[إعادة تقديم])
    ]),
    cover-label(tr([Submitting Institution],[المؤسسة المقدّمة])),span-value(if named{field("institution")}else{[]}),
    cover-label(tr([Lead PI (title, name, position)],[الباحث الرئيسي الأول (الاسم واللقب والمنصب)])),span-value(lead),
    table.cell(rowspan:participants.len()+1,inset:(x:5pt,top:5pt,bottom:5pt),cover-label(tr([List of participants (PI name, collaborative institutions, PI residency)],[قائمة المشاركين (أسماء الباحثين الرئيسيين والمؤسسات التعاونية ومحل إقامة الباحثين الرئيسيين)]))),
    cover-label(tr([PI Name],[اسم الباحث الرئيسي])),
    cover-label(tr([PI Institution],[مؤسسة الباحث الرئيسي])),
    cover-label(tr([PI Residency],[محل إقامة الباحث الرئيسي])),
    ..participants.flatten().map(t=>table.cell(inset:(x:4pt,top:5pt,bottom:5pt),t)),
    cover-label(tr([Total funding requested],[إجمالي التمويل المطلوب])),
    [#field("funding") #tr([USD],[دولار أمريكي])],
    cover-label(tr([Project duration],[مدة المشروع])),
    [#field("duration") #tr([months],[شهور])],
  )
  pagebreak(weak:true)
  set page(numbering:"1",header-ascent:6pt,footer-descent:9pt,
    header:context{
      set text(size:10pt)
      align(end,[#tr([ARG No.:],[رقم منحة البحوث الأكاديمية:]) #field("arg_id")])
      line(length:100%,stroke:.45pt)
    },
    footer:context{
      set text(size:10pt,weight:"bold")
      line(length:100%,stroke:.45pt)
      grid(columns:(1fr,auto),align:(start,end),
        tr([ARG 2#super[nd] Cycle Research Plan Form (#text(fill:red)[Rev. Mar 2024])],[نموذج خطة البحث للدورة الثانية من منحة البحوث الأكاديمية (#text(fill:red)[مُنقح في مارس 2024])]),
        [#tr([Page],[الصفحة]) #counter(page).display("1")])
    })
  set table(inset:(x:4pt,top:3pt,bottom:6pt),align:start+top)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt,justify:false)
  show heading:set block(above:13.95pt,below:4.65pt,sticky:true)
  show heading.where(level:2):set block(above:8pt,below:4.65pt,sticky:true)
  show figure.caption:set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt,justify:false)
  show figure.caption:set text(size:10pt)
  set figure(gap:7pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set par(first-line-indent:0pt,leading:1pt,spacing:1pt)
  show footnote.entry:set text(size:10pt)
  block(width:100%,above:0pt,below:9pt,text(fill:rgb("#365f91"),weight:"bold",tr([Table of Contents],[جدول المحتويات])))
  {
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    show outline.entry: e=>link(e.element.location(),block(width:100%,{
      set text(size:10pt)
      set par(first-line-indent:0pt,justify:false)
      grid(columns:(if e.level==1{0pt}else{12pt},auto,1fr,auto),
        align:(start,start,bottom,end),
        [],e.element.body,repeat[.],e.page(),
      )
    }))
    outline(title:none,depth:2,indent:12pt)
  }
  pagebreak(weak:true)
  let paragraph(b)={
    set par(first-line-indent:if ar{11pt}else{18pt})
    b
  }
  let put(k)=if filled(s(k)){
    if k in ("work-packages","timeline"){
      set table(stroke:.45pt,inset:(x:3pt,top:3pt,bottom:5pt))
      show table.cell:set text(size:if k=="timeline"{8pt}else{10pt})
      paragraph(s(k))
    }else{paragraph(s(k))}
  }
  let h1(t)=heading(level:1,t)
  let h2(t)=heading(level:2,t)
  block(width:100%,above:0pt,below:0pt,text(weight:"bold",tr([Research Plan],[خطة البحث])))
  {
    show heading:set block(above:1.65pt,below:4.65pt,sticky:true)
    h1(tr([0. PROPOSAL SUMMARY],[0. ملخص المقترح البحثي]))
  }
  put("abstract")
  if resubmit{
    h1(tr([1. REBUTTAL (If Applicable)],[1. التفنيد (إذا كان منطبقا)]))
    put("rebuttal")
  }
  h1(tr([2. INTRODUCTION],[2. مقدمة]))
  put("body")
  h2(tr([2.1. BACKGROUND AND PRELIMINARY DATA],[2.1. المعلومات الأساسية والبيانات الأولية]))
  put("background")
  h2(tr([2.2. RESEARCH HYPOTHESIS AND OBJECTIVES],[2.2. فرضية البحث وأهدافه]))
  put("objectives")
  h2(tr([2.3. EXPECTED OUTCOME AND IMPACT OF THE PROJECT],[2.3. النتائج والآثار المتوقعة للمشروع]))
  put("impact")
  h1(tr([3. WORK PLAN],[3. خطة العمل]))
  h2(tr([3.1. METHODOLOGY],[3.1. المنهجية]))
  put("methods")
  h2(tr([3.2. TECHNICAL DESCRIPTION BY WORK PACKAGE],[3.2. الوصف الفني حسب مجموعة العمل]))
  put("work-packages")
  h2(tr([3.3. PROJECT TIMELINE],[3.3. الجدول الزمني للمشروع]))
  if filled(get("timeline_plan")){
    let tasks=str(get("timeline_plan")).split("\n").filter(l=>l.contains("|")).map(l=>{
      let parts=l.split("|")
      let active=parts.at(1,default:"").split(",").map(v=>v.trim())
      let months=active.map(v=>{
        let bounds=v.split("-").map(x=>x.trim())
        if bounds.len() in (1,2) and bounds.all(x=>x.match(regex("^[0-9]{1,2}$"))!=none){
          let a=int(bounds.first())
          let b=int(bounds.last())
          if a<=b{range(a,b+1)}else{()}
        }else{()}
      }).flatten()
      (parts.first().trim(),months)
    })
    {
      set text(size:8pt)
      set table(stroke:.4pt,inset:(x:1pt,top:3pt,bottom:4pt),align:center+horizon)
      table(columns:(80pt,..range(36).map(_=>1fr)),
        table.header(
          table.cell(rowspan:2,tr([Work package],[مجموعة العمل])),
          ..range(3).map(y=>table.cell(colspan:12,[#tr([Year],[السنة]) #(y+1)])),
          ..range(36).map(i=>str(calc.rem(i,12)+1)),
        ),
        ..tasks.map(task=>{
          let (name,months)=task
          (table.cell(align:start+horizon,name),..range(1,37).map(m=>table.cell(fill:if m in months{luma(150)}else{none},[])))
        }).flatten(),
      )
    }
  }
  put("timeline")
  h1(tr([4. PROJECT MANAGEMENT],[4. إدارة المشروع]))
  put("management")
  h2(tr([4.1. SYNERGY AND RELEVANCE OF THE RESEARCH TEAM],[4.1. التآزر والارتباط بين فريق البحث]))
  put("team")
  h2(tr([4.2. ETHICAL AND REGULATORY REQUIREMENTS],[4.2. المتطلبات الأخلاقية والتنظيمية]))
  put("ethics")
  h2(tr([4.3. DISSEMINATION AND IMPLEMENTATION OF RESULTS],[4.3. نشر النتائج وتنفيذها]))
  put("dissemination")
  if filled(s("bibliography")) or filled(s("bib_manual")){
    pagebreak(weak:true)
    h1(tr([5. REFERENCES],[5. المراجع]))
    render-bib(s("bibliography"))
  }else{
    h1(tr([5. REFERENCES],[5. المراجع]))
  }

  // Filled fields belonging to another official form or attachment remain in the manuscript.
  let omitted-field-notice(keys, en, zh, tw, ko, ar, private:false) = {
    if (not private or not meta.is_blind) and keys.any(k => slots.at(k,default:none) not in (none,"",[],[ ],())) {
      let lang = meta.at("lang", default:"en")
      let code = meta.at("lang_code", default:"en")
      let notice = if lang in ("zh-TW","zh-HK","zh-Hant") { "目前匯出稿未包含已填寫的其他欄目。" + tw }
      else if code == "zh" { "当前导出件不包含已填写的其他栏目。" + zh }
      else if code == "ko" and ko != en { "현재 내보내기에 다른 양식의 입력 내용이 포함되어 있지 않습니다. " + ko }
      else if code == "ar" and ar != en { "هذا التصدير لا يتضمن محتوى النموذج الآخر. " + ar }
      else { "Content entered for another form is not included in this export. " + en }
      block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,breakable:true,text(notice))
    }
  }
  if meta.at("application",default:"new") != "resubmit" {
    omitted-field-notice(
      (
      "rebuttal",
    ),
      "Choose Resubmission under Application type to review the rebuttal.",
      "请切换“重新申请”查看答复说明。",
      "請切換“重新申請”查看答覆說明。",
      "Choose Resubmission under Application type to review the rebuttal.",
      "اختر إعادة التقديم ضمن نوع الطلب لمراجعة الرد على الملاحظات.",
    )
  }
}
