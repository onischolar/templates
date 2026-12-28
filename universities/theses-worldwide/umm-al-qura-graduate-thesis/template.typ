#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let p(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in ("",none,[],[ ],())
  let ar=str(p("lang",d:"ar-SA")).starts-with("ar")
  let lng=if ar{"ar"}else{"en"}
  let tr(e,a)=if ar{a}else{e}
  let named=not meta.is_blind
  let candidate=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let phd=p("degree",d:"masters")=="phd"
  let bs=int(p("font_size",d:"16"))*1pt
  let lead=24pt - bs
  let degree(a)=if a{if phd{[الدكتوراه]}else{[الماجستير]}}else{if phd{[Doctorate]}else{[Master’s]}}
  let merge-primary(k) = {
    let a = s("abstract")
    let b = s(k)
    if b in (none, [], [ ]) or b == a { a }
    else if a in (none, [], [ ]) { b }
    else { a; parbreak(); b }
  }
  let full= (
    has(s("body")) or has(s("abstract")) or has(s("abstract_ar")) or has(s("abstract_en")) or has(s("bibliography")) or has(s("appendix"))
    or has(s("bib_manual"))
    or (not meta.is_blind and (has(s("dedication")) or has(s("acknowledgements"))))
  )
  show:oni-academic-defaults.with(continued:(i,last)=>if i>0{block(width:100%,{align(center,tr([Continued],[تابع]));v(5pt)})},repeat-caption:true)
  set document(title:if has(meta.title){meta.title}else{tr([Graduate Thesis],[الرسالة العلمية])},author:if has(candidate){(candidate,)}else{()})
  let dims=(paper:"a4",margin:(left:25mm,right:35mm,top:30mm,bottom:51mm))
  set page(..dims,header:none,footer:none)
  set text(font:latin-serif,lang:lng,size:bs,top-edge:bs,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
  let middle(c,n:16pt,bold:false)=if has(c){align(center,text(c,size:n,top-edge:n,weight:if bold{"bold"}else{"regular"}))}
  let title(a)=if a==ar{meta.title}else if a{p("title_ar")}else{p("title_en")}
  let name(a)=if not named{""}else if a==ar{candidate}else if a{p("author_ar")}else{p("author_en")}
  let local(k,a)=if a==ar{p(k)}else if a{p(k+"_ar")}else{p(k+"_en")}
  let institutional()={
    set text(lang:"ar",dir:rtl,size:12pt,top-edge:12pt)
    set align(right)
    set par(leading:3pt,spacing:3pt)
    [المملكة العربية السعودية]
    linebreak()
    [وزارة التعليم]
    linebreak()
    [جامعة أم القرى]
    if has(p("college")){linebreak();p("college")}
    if has(p("department")){linebreak();p("department")}
  }
  let mark=if named and has(s("emblem")){show figure:it=>it.body;block(width:32mm,s("emblem"))}else{box(width:32mm,height:24mm)}
  {
    set text(dir:ltr)
    grid(columns:(32mm,1fr),column-gutter:10pt,align:(left+top,right+top),mark,block(width:100%, institutional()))
  }
  v(1fr)
  middle(title(true),n:20pt,bold:true)
  if has(title(false)){set text(lang:"en");middle(title(false),n:18pt,bold:true)}
  v(1fr)
  middle(tr([A thesis submitted in partial fulfillment of the requirements for the #degree(false) degree #if has(p("program")){[in #p("program")]}],[رسالة مقدمة لاستكمال متطلبات درجة #degree(true) #if has(p("program")){[في #p("program")]}]),n:16pt)
  v(1fr)
  if has(candidate){middle(tr([Prepared by],[إعداد]),n:16pt,bold:true);middle(candidate)}
  if named and has(p("student_id")){middle([#p("student_id")],n:14pt)}
  v(1fr)
  if named and has(p("advisor")){
    middle(tr([Supervisor],[إشراف]),n:16pt,bold:true)
    middle(p("advisor"))
    middle(p("advisor_rank"),n:14pt)
  }
  v(1fr)
  if has(p("volume")){middle([#tr([Volume],[الجزء]) #p("volume")])}
  middle(p("date"),n:14pt)
  if full{
    pagebreak()
    align(center+horizon,text(lang:"ar",size:30pt,[بسم الله الرحمن الرحيم]))
    let front(h,c)={
      pagebreak(weak:true)
      {show heading:set align(center);heading(numbering:none,outlined:false,h)}
      v(10pt)
      c
    }
    set heading(numbering:none)
    show heading:set text(size:18pt,top-edge:18pt,weight:"bold")
    show heading:set block(above:12pt,below:6pt,sticky:true)
    let abstract(a)={
      set text(lang:if a{"ar"}else{"en"},dir:if a{rtl}else{ltr},size:14pt,top-edge:14pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
      front(if a{[المستخلص]}else{[Abstract]},{
        let rows=(
          (if a{[عنوان البحث]}else{[Title]},title(a)),
          (if a{[اسم الباحث]}else{[Researcher]},name(a)),
          (if a{[الدرجة العلمية]}else{[Degree]},degree(a)),
          (if a{[العام الدراسي]}else{[Academic Year]},p("date")),
          (if a{[الجامعة]}else{[University]},if a{[جامعة أم القرى]}else{[Umm Al-Qura University]}),
          (if a{[القسم]}else{[Department]},local("department",a)),
          (if a{[التخصص]}else{[Specialization]},local("program",a)),
          (if a{[المشرف]}else{[Supervisor]},if named{local("advisor",a)}else{""})
        ).filter(x=>has(x.last()))
        grid(columns:(38mm,1fr),stroke:.5pt,inset:(x:5pt,top:4pt,bottom:8pt),align:start+top,..rows.map(((k,v))=>(strong(k),v)).flatten())
        v(12pt)
        {set par(first-line-indent:(amount:18pt,all:true),justify:true,leading:10pt,spacing:14pt);if a==ar{merge-primary(if a{"abstract_ar"}else{"abstract_en"})}else if a{s("abstract_ar")}else{s("abstract_en")}}
        let keys=if a==ar{p("keywords")}else if a{p("keywords_ar")}else{p("keywords_en")}
        if has(keys){v(8pt);strong(if a{[الكلمات المفتاحية:]}else{[Keywords:]});h(.3em);keys}
      })
    }
    let abstract-content(a)=if a==ar{merge-primary(if a{"abstract_ar"}else{"abstract_en"})}else if a{s("abstract_ar")}else{s("abstract_en")}
    let abstract-keywords(a)=if a==ar{p("keywords")}else if a{p("keywords_ar")}else{p("keywords_en")}
    for a in (true,false) {
      if has(abstract-content(a)) or has(abstract-keywords(a)) {abstract(a)}
    }
    if named and has(s("dedication")){front(tr([Dedication],[الإهداء]),s("dedication"))}
    if named and has(s("acknowledgements")){front(tr([Acknowledgements],[الشكر والتقدير]),s("acknowledgements"))}
    context{
      if query(heading.where(outlined:true)).len()>0{front(tr([Table of Contents],[فهرس الموضوعات]),outline(title:none,depth:4))}
      if query(figure.where(kind:table)).len()>0{front(tr([List of Tables],[قائمة الجداول]),outline(title:none,target:figure.where(kind:table)))}
      if query(figure.where(kind:image)).len()>0{front(tr([List of Figures],[قائمة الأشكال]),outline(title:none,target:figure.where(kind:image)))}
    }
    pagebreak(weak:true)
    counter(page).update(1)
  }
  set page(numbering:if full{"1"}else{none},footer:if full{context {set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt);align(center,counter(page).display("1"))}}else{none},footer-descent:5.8mm)
  set text(font:latin-serif,lang:lng,size:bs,top-edge:bs,bottom-edge:0pt)
  set par(first-line-indent:(amount:if ar{2*bs}else{18pt},all:true),justify:true,leading:lead,spacing:lead + 4pt)
  let ordinal=("الأول","الثاني","الثالث","الرابع","الخامس","السادس","السابع","الثامن","التاسع","العاشر")
  let chap(..nums)={
    let v=nums.pos()
    if v.len()==1{if ar and v.first()<=ordinal.len(){[الفصل #ordinal.at(v.first() - 1)]}else{[Chapter #v.first()]}}
    else{numbering("1.1",..v)}
  }
  set heading(numbering:chap)
  show heading:set text(size:18pt,top-edge:18pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:16pt,below:lead,sticky:true)
  show heading.where(level:1):it=>{
    pagebreak(weak:true)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    align(center,it)
  }
  set figure(numbering:n=>numbering("1.1",counter(heading).get().first(),n),gap:8pt)
  set math.equation(numbering:n=>[(#numbering("1.1",counter(heading).get().first(),n))])
  show figure.caption:set text(size:14pt,top-edge:14pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(inset:(x:4pt,top:4pt,bottom:8pt),align:start+top)
  show table:set text(size:14pt,top-edge:14pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:12pt,top-edge:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  counter(heading).update(0)
  if has(s("body")){s("body")}
  if has(s("bibliography")){
    pagebreak(weak:true)
    let es=slots.bib_entries
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    if es.len()>0 and es.all(e=>e.label==none) and es.any(e=>e.lang=="ar") and es.any(e=>e.lang!="ar"){
      heading(numbering:none,tr([Arabic References],[المراجع العربية]))
      s("bib_manual")
      oni-bib-default(mode:"hanging",entries:es.filter(e=>e.lang=="ar"))
      heading(numbering:none,tr([Other References],[المراجع الأجنبية]))
      oni-bib-default(mode:"hanging",entries:es.filter(e=>e.lang!="ar"))
    }else{
      heading(numbering:none,tr([References],[المراجع]))
      render-bib(s("bibliography"),hanging-indent:18pt)
    }
  }
  if has(s("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1.1",supplement:tr([Appendix],[ملحق]))
    set figure(numbering:n=>[#counter(heading).display("A").#n])
    set math.equation(numbering:n=>[(#counter(heading).display("A").#n)])
    s("appendix")
  }
}
