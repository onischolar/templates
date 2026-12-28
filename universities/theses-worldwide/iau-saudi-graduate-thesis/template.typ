#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let p(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let ar=str(p("lang",d:"ar-SA")).starts-with("ar")
  let lng=if ar{"ar"}else{"en"}
  let tr(e,a)=if ar{a}else{e}
  let named=not meta.is_blind
  let candidate=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let degree=p("degree",d:"masters")
  let part=p("document_part",d:"full")
  let af=("Simplified Arabic",)+latin-serif
  let face=if ar{af}else{latin-serif}
  let full= (
    has(s("body")) or has(s("abstract")) or has(s("abstract_ar")) or has(s("abstract_en")) or has(s("bibliography")) or has(s("appendix"))
    or (not meta.is_blind and (has(s("acknowledgements"))))
  )
  show:oni-academic-defaults.with(continued:(i,last)=>if i>0{block(width:100%,{align(center,tr([Continued],[تابع]));v(5pt)})},repeat-caption:true)
  set document(title:if has(meta.title){meta.title}else{tr([Graduate thesis],[الرسالة العلمية])},author:if has(candidate){(candidate,)}else{()})
  let geometry(a)=(paper:"a4",margin:(left:if a{25mm}else{35mm},right:if a{35mm}else{25mm},top:25mm,bottom:25mm))
  set page(..geometry(ar),header:none,footer:none)
  set text(font:face,lang:lng,size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
  let nm(a)=if not named{""}else if a==ar{candidate}else if a{p("author_ar")}else{p("author_en")}
  let title(a)=if a==ar{meta.title}else if a{p("title_ar")}else{p("title_en")}
  let alternate(k,a)=if a==ar{p(k)}else if a{p(k+"_ar")}else{p(k+"_en")}
  let department-name(a)={
    let value=alternate("department",a)
    if has(value){
      if a and not value.starts-with("قسم "){[قسم #value]}
      else if not a and not lower(value).starts-with("department"){[Department of #value]}
      else{value}
    }
  }
  let degree-name(a)=if a{if degree=="masters"{[الماجستير]}else if degree=="islamic_phd"{[الدكتوراه]}else{[دكتوراه الفلسفة]}}else{if degree=="masters"{[Master]}else if degree=="islamic_phd"{[Doctor]}else{[Doctor of Philosophy]}}
  let middle(c,n:14pt,bold:false)=if has(c){align(center,text(c,size:n,top-edge:n,weight:if bold{"bold"}else{"regular"}))}
  let letterhead()={
    set text(font:af,lang:"ar",size:10pt,top-edge:10pt)
    set par(leading:2pt,spacing:2pt)
    grid(columns:(1fr,1.6fr,1fr),column-gutter:4pt,align:center+top,
      [المملكة العربية السعودية #linebreak() Kingdom of Saudi Arabia],
      {
        if named and has(s("emblem")){show figure:it=>it.body;block(width:20mm,s("emblem"),above:0pt,below:4pt)}
        middle([جامعة الإمام عبدالرحمن بن فيصل],n:11pt,bold:true)
        {set text(font:latin-serif,lang:"en",dir:ltr);middle([IMAM ABDULRAHMAN BIN FAISAL UNIVERSITY],n:9pt,bold:true)}
      },
      [وزارة التعليم #linebreak() Ministry of Education])
    align(center,block(width:100%,inset:(y:4pt),stroke:(bottom:.5pt),[عمادة الدراسات العليا #h(1em) Deanship of Graduate Studies]))
  }
  let cover(a)={
    set text(font:if a{af}else{latin-serif},lang:if a{"ar"}else{"en"},dir:if a{rtl}else{ltr},size:12pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    letterhead()
    v(22mm)
    middle(title(a),n:if a{22pt}else{18pt},bold:true)
    v(1fr)
    middle(if a{[رسالة]}else{[A Thesis]},n:if a{16pt}else{14pt})
    if a{
      middle([مقدمة #if has(department-name(a)){[إلى #department-name(a) ]}استكمالاً لمتطلبات الحصول على درجة #degree-name(a) #if has(alternate("program",a)){[في #alternate("program",a)]}],n:16pt)
    }else{
      middle([Submitted #if has(department-name(a)){[to the #department-name(a) ]}in Partial Fulfillment of the Requirements for the Degree of #degree-name(a) #if has(alternate("program",a)){[in #alternate("program",a)]}],n:14pt)
    }
    v(1fr)
    if has(nm(a)){middle(if a{[إعداد]}else{[Submitted by]},n:if a{18pt}else{14pt});middle(nm(a),n:if a{16pt}else{14pt})}
    v(1fr)
    if has(alternate("college",a)){middle(alternate("college",a),n:14pt)}
    if has(p("hijri_year")) or has(p("submitted")){middle([#p("hijri_year") #h(1em) #p("submitted")],n:if a{16pt}else{14pt})}
    v(25mm)
  }
  let abstract-content(a)={
    let primary=if a==ar{s("abstract")}else{none}
    let specific=if a{s("abstract_ar")}else{s("abstract_en")}
    if has(primary) and has(specific) and primary!=specific { [#primary#parbreak()#specific] }
    else if has(primary){primary}else{specific}
  }
  let abstract-keywords(a)=if a==ar{p("keywords")}else if a{p("keywords_ar")}else{p("keywords_en")}
  let has-abstract(a)=has(abstract-content(a)) or has(abstract-keywords(a))
  let abstract-page(a)={
    set text(font:if a{af}else{latin-serif},lang:if a{"ar"}else{"en"},dir:if a{rtl}else{ltr},size:12pt,top-edge:12pt,bottom-edge:0pt)
    set par(leading:6pt,spacing:6pt,first-line-indent:(amount:18pt,all:true),justify:true)
    {set par(first-line-indent:0pt);middle(if a{[المستخلص]}else{[Abstract]},n:14pt,bold:true)}
    v(8pt)
    let content=abstract-content(a)
    if has(content){content}
    let kws=abstract-keywords(a)
    if has(kws){v(8pt);{set par(first-line-indent:0pt,justify:false);strong(if a{[كلمات دالة:]}else{[Keywords:]});h(.3em);kws}}
  }
  if part!="full"{
    let a=part=="abstract_ar"
    set page(..geometry(a),header:none,footer:none)
    cover(a)
    if has-abstract(a){
      pagebreak()
      abstract-page(a)
    }
  }else{
    cover(ar)
    if full{
      pagebreak()
      cover(ar)
      pagebreak()
      middle(tr([THESIS APPROVAL],[إجازة الرسالة]),n:14pt,bold:true)
      v(12mm)
      middle(meta.title,n:if ar{22pt}else{18pt},bold:true)
      v(8mm)
      if has(candidate){middle(tr([Prepared by],[أعدها الطالب / الطالبة]));middle(candidate)}
      v(8mm)
      if has(p("approved")){middle(tr([This thesis was examined on #p("approved") and approved.],[نوقشت هذه الرسالة بتاريخ #p("approved") وتم إجازتها.]))}
      if named{
        v(12mm)
        grid(columns:(1fr,1fr),column-gutter:18mm,align:center+top,
          {middle(tr([Supervisor],[المشرف]));middle(p("supervisor"));v(12mm);line(length:100%,stroke:.5pt)},
          {middle(tr([Co-supervisor (if any)],[المشرف المساعد (إن وجد)]));middle(p("co_supervisor"));v(12mm);line(length:100%,stroke:.5pt)})
        v(14mm)
        middle(tr([Examination Committee],[أعضاء لجنة المناقشة]),n:14pt,bold:true)
        v(8pt)
        let members=range(1,5).map(i=>([ #i. ],p("examiner_"+str(i)),line(length:90%,stroke:.5pt))).flatten()
        grid(columns:(15pt,1.5fr,1fr),column-gutter:12pt,row-gutter:14pt,align:start+top,
          [],strong(tr([Name],[الاسم])),strong(tr([Signature],[التوقيع])),..members)
      }
      pagebreak()
      align(center+horizon,text(font:af,lang:"ar",size:26pt,[بسم الله الرحمن الرحيم]))
      if named and has(s("acknowledgements")){
        pagebreak()
        middle(tr([Acknowledgements],[الشكر والتقدير]),n:14pt,bold:true)
        v(12pt)
        s("acknowledgements")
      }
      set heading(numbering:none)
      show heading:set text(size:14pt,weight:"bold")
      show heading:set par(first-line-indent:0pt)
      let list(title,e)={
        pagebreak(weak:true)
        {show heading:set align(center);heading(numbering:none,outlined:false,title)}
        v(14pt)
        set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
        e
      }
      context{
        if query(heading.where(outlined:true)).len()>0{list(tr([Table of Contents],[فهرس المحتويات]),outline(title:none,depth:4))}
        if query(figure.where(kind:table)).len()>0{list(tr([List of Tables],[قائمة الجداول]),outline(title:none,target:figure.where(kind:table)))}
        if query(figure.where(kind:image)).len()>0{list(tr([List of Figures],[قائمة الأشكال]),outline(title:none,target:figure.where(kind:image)))}
      }
      counter(page).update(0)
      pagebreak(weak:true)
    }
    set page(numbering:if full{"1"}else{none},header:if full{context align(center,counter(page).display("1"))}else{none},header-ascent:11mm,footer:none)
    set text(font:face,lang:lng,size:12pt,top-edge:12pt,bottom-edge:0pt)
    set par(first-line-indent:(amount:18pt,all:true),justify:true,leading:6pt,spacing:6pt)
    set heading(numbering:"1.1")
    show heading:set text(size:14pt,top-edge:14pt,weight:"bold")
    show heading:set par(first-line-indent:0pt,justify:false)
    show heading:set block(above:13pt,below:6pt,sticky:true)
    show heading.where(level:1):it=>{
      pagebreak(weak:true)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      align(center,it)
    }
    set figure(numbering:n=>numbering("1.1",counter(heading).get().first(),n),gap:8pt)
    set math.equation(numbering:n=>[(#numbering("1.1",counter(heading).get().first(),n))])
    show figure.caption:set text(size:12pt,top-edge:12pt)
    show figure.caption:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
    show figure.caption:set align(center)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    set table(inset:(x:4pt,top:4pt,bottom:7pt),align:start+top)
    show table:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
    show footnote.entry:set text(size:10pt,top-edge:10pt)
    show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    counter(heading).update(0)
    if has(s("body")){s("body")}
    if has(s("bibliography")){
      pagebreak(weak:true)
      heading(numbering:none,tr([References],[المراجع]))
      set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
      render-bib(s("bibliography"),hanging-indent:18pt)
    }
    if has(s("appendix")){
      pagebreak(weak:true)
      counter(heading).update(0)
      set heading(numbering:"A.1.1",supplement:tr([Appendix],[ملحق]))
      set figure(numbering:n=>[#counter(heading).display("A").#n])
      set math.equation(numbering:n=>[(#counter(heading).display("A").#n)])
      s("appendix")
    }
    if full and (has-abstract(ar) or has-abstract(not ar)){
      pagebreak(weak:true)
      set page(..geometry(ar),header:none,footer:none,numbering:none)
      if has-abstract(ar){abstract-page(ar)}
      if has-abstract(not ar){
        if has-abstract(ar){pagebreak()}
        abstract-page(not ar)
      }
    }
  }

  if (part=="abstract_en") and (has(s("abstract_ar")) or (ar and has(s("abstract")))) {
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(if meta.lang_code == "ar" { "المستخلص العربي غير مدرج في ملف المستخلص الإنجليزي. اختر المستخلص العربي أو الرسالة كاملة لمراجعته." } else { "The Arabic abstract is not in the English abstract file. Choose Arabic abstract or Full thesis to review it." }))
  }

  if (part=="abstract_ar") and (has(s("abstract_en")) or (not ar and has(s("abstract")))) {
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(if meta.lang_code == "ar" { "المستخلص الإنجليزي غير مدرج في ملف المستخلص العربي. اختر المستخلص الإنجليزي أو الرسالة كاملة لمراجعته." } else { "The English abstract is not in the Arabic abstract file. Choose English abstract or Full thesis to review it." }))
  }
}
