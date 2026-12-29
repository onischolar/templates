#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let slot(k)=slots.at(k,default:none)
  let valid(c)=c not in (none,"",[],[ ],())
  let ar=str(get("lang",d:"ar-SA")).starts-with("ar")
  let L(e,a)=if ar{a}else{e}
  let lang=L("en","ar")
  let font=L(latin-serif,("Traditional Arabic",)+latin-serif)
  let size=L(14pt,18pt)
  let lead=L(14pt,3pt)
  let visible=not meta.is_blind
  let author=if visible and meta.authors.len()>0{meta.authors.first().name}else{""}
  let phd=get("degree",d:"masters")=="phd"
  let degree=L(if phd{[Doctor of Philosophy]}else{[Master of Sciences]},if phd{[الدكتوراه]}else{[الماجستير]})
  let short-degree=L(if phd{[PhD]}else{[MSc]},degree)
  let full= (
    valid(slot("body")) or valid(slot("abstract")) or valid(slot("appendix")) or valid(slot("bibliography"))
    or valid(slot("abstract_ar"))
    or valid(slot("abstract_en"))
    or valid(slot("abbreviations"))
    or (not meta.is_blind and (valid(slot("dedication")) or valid(slot("acknowledgements"))))
  )
  let margins=(top:25mm,bottom:25mm,left:L(35mm,25mm),right:L(25mm,35mm))
  let centerline(c,s,b:false)=if valid(c){align(center,text(size:s,top-edge:if ar{"bounds"}else{s},bottom-edge:if ar{"bounds"}else{0pt},weight:if b{"bold"}else{"regular"},[#c]))}
  let line(c)=if valid(c){c;linebreak()}
  let identity()={
    set text(size:12pt,top-edge:if ar{"bounds"}else{12pt},bottom-edge:if ar{"bounds"}else{0pt})
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    set align(start)
    L([Kingdom of Saudi Arabia],[المملكة العربية السعودية]);linebreak()
    L([Ministry of Education],[وزارة التعليم]);linebreak()
    L([Taibah University],[جامعة طيبة]);linebreak()
    line(get("college"))
    if valid(get("department")){get("department")}
  }
  let logo=if visible and valid(slot("emblem")){show figure:it=>it.body;block(width:30mm,slot("emblem"))}else{box(width:30mm,height:23mm)}
  let cover(outer)={
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
    if outer{
      grid(columns:(1fr,30mm),column-gutter:12pt,align:(start+top,end+top),block(width:100%,identity()),logo)
      v(10pt)
    }else{v(40mm)}
    centerline(meta.title,24pt,b:true)
    v(1fr)
    if valid(author){centerline(L([By],[إعداد]),16pt,b:true);centerline(author,16pt,b:true)}
    if visible and valid(get("student_id")){centerline(get("student_id"),16pt,b:true)}
    v(1fr)
    centerline(L([A thesis submitted for the requirements of the degree of],[رسالة مقدمة لاستكمال متطلبات الحصول على درجة]),16pt,b:ar)
    centerline(degree,16pt,b:ar)
    centerline(get("department"),16pt,b:ar)
    centerline(get("program"),16pt,b:ar)
    v(1fr)
    if visible and (valid(get("advisor")) or valid(get("co_supervisor"))){
      centerline(L([Supervised by],[إشراف]),16pt,b:ar)
      centerline(get("advisor"),16pt,b:ar)
      centerline(get("advisor_bio"),16pt,b:ar)
      centerline(get("co_supervisor"),16pt,b:ar)
    }
    v(1fr)
    centerline(get("date"),16pt,b:ar)
    v(10mm)
  }
  set page(paper:"a4",margin:margins,header:none,footer:none)
  set text(font:font,lang:lang,size:size,top-edge:"bounds",bottom-edge:"bounds")
  set table(stroke:none,inset:(x:4pt,top:4pt,bottom:6pt),align:start+top)
  set document(title:if valid(meta.title){meta.title}else{L([Thesis],[رسالة علمية])},author:if valid(author){(author,)}else{()})
  set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  cover(true)
  if full{
    let letters=("أ","ب","ج","د","هـ","و","ز","ح","ط","ي","ك","ل","م","ن","س","ع","ف","ص","ق","ر","ش","ت","ث","خ","ذ","ض","ظ","غ")
    let folio(n)=if ar{letters.at(n - 1,default:str(n))}else{numbering("I",n)}
    counter(page).update(1)
    pagebreak(weak:true)
    set page(numbering:folio,header:context{align(center,move(dx:L(-5mm,5mm),text(size:12pt,folio(counter(page).get().first()))))},header-ascent:8mm)
    align(center+horizon,text(size:L(16pt,24pt),weight:"bold",L([In the Name of Allah, the Most Merciful the Most Gracious],[بسم الله الرحمن الرحيم])))
    pagebreak(weak:true)
    set page(header:none)
    cover(false)
    pagebreak(weak:true)
    set page(numbering:folio,header:context{align(center,move(dx:L(-5mm,5mm),text(size:12pt,folio(counter(page).get().first()))))},header-ascent:8mm)
    {
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
      if not ar{identity()}
      v(10pt)
      centerline(L([Committee's Approval],[إجازة الرسالة العلمية]),L(16pt,20pt),b:true)
      v(12pt)
      centerline(meta.title,24pt,b:true)
      v(1fr)
      centerline(author,L(12pt,16pt))
      v(1fr)
      centerline(L([This thesis has been approved and accepted in partial fulfilment of the requirements for the degree of #short-degree],[رسالة مقدمة لاستكمال متطلبات الحصول على درجة #degree]),L(12pt,16pt))
      centerline(get("department"),L(12pt,16pt))
      centerline(get("program"),L(12pt,16pt))
      v(1fr)
      align(start,strong(L([Examination Committee],[أعضاء لجنة المناقشة])))
      set text(size:L(12pt,16pt))
      let roles=L(([Internal Examiner],[External Examiner],[Co-Advisor],[Advisor]),([مشرف رئيس],[مشرف مشارك],[مشرف خارجي],[مشرف داخلي]))
      let entries=if visible{str(get("committee")).split("\n").filter(x=>x!="")}else{()}
      if entries.len()>roles.len(){roles=roles+range(entries.len()-roles.len()).map(_=>L([Examiner],[مناقش]))}
      grid(columns:(25mm,1.6fr,1fr,1fr,22mm),stroke:.5pt,inset:(x:4pt,top:5pt,bottom:7pt),align:start+top,
        ..L(([],[Name],[Rank],[Field],[Signature]),([],[الاسم],[المرتبة العلمية],[التخصص],[التوقيع])).map(strong),
        ..roles.enumerate().map(((i,role))=>{
          let fields=entries.at(i,default:"").split(regex("[ \t]*\\|[ \t]*"))
          (role,fields.at(0,default:""),fields.at(1,default:""),fields.at(2,default:""),box(height:10mm))
        }).flatten()
      )
      v(1fr)
      centerline(if visible{get("approved")}else{""},L(12pt,16pt),b:true)
    }
    let front(h,c,listed:true)={
      pagebreak(weak:true)
      if listed{heading(numbering:none,h)}else{align(if ar{center}else{left},strong(h))}
      v(8pt)
      c
    }
    show heading:set text(size:L(14pt,20pt),weight:"bold")
    show heading:set align(if ar{center}else{left})
    front(L([Copyright],[حقوق النشر]),{
      v(1fr)
      text(size:L(14pt,16pt),weight:"bold",L([All rights are reserved to the university. Prior written permission from the author or academic department is required for any copying, translation or reproduction. Quotations require proper citation. Include this page in every additional copy.],[جميع الحقوق محفوظة للجامعة، ولا يجوز نسخ الرسالة أو ترجمتها أو إعادة نشرها كلياً أو جزئياً دون إذن خطي مسبق من صاحب الرسالة أو القسم العلمي. يجب توثيق الاقتباس منها وإرفاق هذه الصفحة مع النسخ الإضافية.]))
      v(1fr)
    })
    if visible and valid(slot("dedication")){front(L([Dedication],[الإهداء]),slot("dedication"))}
    if visible and valid(slot("acknowledgements")){front(L([Acknowledgment],[الشكر والتقدير]),slot("acknowledgements"))}
    let primary-abstract=(slot("abstract"),slot(if ar{"abstract_ar"}else{"abstract_en"})).filter(valid).join(parbreak())
    if valid(primary-abstract){front(L([Abstract],[المستخلص]),{
      set text(size:L(12pt,16pt),top-edge:"bounds",bottom-edge:"bounds")
      set par(leading:5pt,spacing:5pt,first-line-indent:0pt)
      strong(meta.title);linebreak()
      if valid(author){strong(author);linebreak()}
      set text(size:L(12pt,16pt))
      primary-abstract
      if valid(meta.at("keywords",default:())){v(12pt);meta.keywords}
    })}
    if valid(slot("abstract_en")) and ar{front([Abstract],{set text(font:latin-serif,lang:"en",dir:ltr,size:12pt,top-edge:"bounds",bottom-edge:"bounds");set par(leading:5pt,spacing:5pt);set align(left);if valid(get("title_en")){strong(get("title_en"));linebreak()};if visible and valid(get("author_en")){strong(get("author_en"));linebreak()};slot("abstract_en")})}
    if valid(slot("abstract_ar")) and not ar{front([المستخلص],{set text(font:("Traditional Arabic",)+latin-serif,lang:"ar",dir:rtl,size:16pt,top-edge:"bounds",bottom-edge:"bounds");set par(leading:5pt,spacing:5pt);set align(right);if valid(get("title_ar")){strong(get("title_ar"));linebreak()};if visible and valid(get("author_ar")){strong(get("author_ar"));linebreak()};slot("abstract_ar")})}
    if not ar{
      front([Table of Contents],text(size:12pt,outline(title:none,depth:4)))
      context{
        if query(figure.where(kind:table)).len()>0{front([List of Tables],text(size:12pt,outline(title:none,target:figure.where(kind:table))))}
        if query(figure.where(kind:image)).len()>0{front([List of Figures],text(size:12pt,outline(title:none,target:figure.where(kind:image))))}
      }
      if valid(slot("abbreviations")){front([List of Abbreviations],slot("abbreviations"))}
    }
    pagebreak(weak:true)
    counter(page).update(1)
  }
  set page(header:if full{context{
    if not query(heading.where(level:1)).any(h=>h.location().page()==here().page()){
      align(center,move(dx:L(-5mm,5mm),text(size:12pt,counter(page).display("1"))))
    }
  }}else{none},header-ascent:8mm,numbering:if full{"1"}else{none})
  {
  show:oni-academic-defaults
  set text(font:font,lang:lang,size:size,top-edge:if ar{"bounds"}else{size},bottom-edge:if ar{"bounds"}else{0pt})
  set par(first-line-indent:(amount:15mm,all:true),justify:true,leading:lead,spacing:lead)
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(weight:"bold",size:L(14pt,18pt))
  show heading.where(level:1):set text(size:L(18pt,22pt))
  show heading.where(level:2):set text(size:L(16pt,20pt))
  show heading:set block(above:L(14pt,12pt),below:lead,sticky:true)
  show heading.where(level:1):h=>{pagebreak(weak:true);h}
  set footnote(numbering:if ar{"(1)"}else{"1"})
  show footnote.entry:set text(size:L(12pt,14pt))
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.caption:set text(size:L(10pt,14pt))
  show figure.caption:set align(start)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  set figure(gap:8pt,numbering:"1")
  show figure.where(kind:table):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(stroke:.5pt,inset:(x:4pt,top:4pt,bottom:8pt),align:start+top)
  show table:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show table:set text(size:L(12pt,14pt))
  counter(heading).update(0)
  slot("body")
  if valid(slot("bibliography")){
    heading(numbering:none,L([References],[المراجع]))
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    render-bib(slot("bibliography"),hanging-indent:15mm,leading:4pt,entry-spacing:4pt)
  }
  if valid(slot("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:L([Appendix],[ملحق]))
    slot("appendix")
  }
  }
  if full and ar{
    set text(size:14pt,top-edge:"bounds",bottom-edge:"bounds")
    show heading:set text(size:20pt,weight:"bold")
    show heading:set align(center)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    let endlist(h,c)={pagebreak(weak:true);heading(numbering:none,h);v(12pt);text(size:14pt,c)}
    endlist([قائمة المحتويات],outline(title:none,depth:4))
    context{
      if query(figure.where(kind:table)).len()>0{endlist([قائمة الجداول],outline(title:none,target:figure.where(kind:table)))}
      if query(figure.where(kind:image)).len()>0{endlist([قائمة الأشكال],outline(title:none,target:figure.where(kind:image)))}
    }
    if valid(slot("abbreviations")){endlist([قائمة الرموز],slot("abbreviations"))}
  }
}
