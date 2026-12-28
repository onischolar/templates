#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let filled(x)=x not in (none,"",[],[ ])
  let ar=str(get("lang",d:"ar-SA")).starts-with("ar")
  let lng=if ar{"ar"}else{"en"}
  let tr(en,ara)=if ar{ara}else{en}
  let named=not meta.is_blind
  let candidate=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let title=meta.title
  let phd=get("degree",d:"masters")=="phd"
  let size=if ar{16pt}else{14pt}
  let lead=size*.15
  let arabic-face=("Sakkal Majalla",)+latin-serif
  let english-face=latin-serif
  let body-face=if ar{arabic-face}else{english-face}
  let degree-en=if phd{[Doctor of Philosophy]}else{[Master’s degree]}
  let degree-ar=if phd{[الدكتوراه]}else{[الماجستير]}
  let has-body= (
    filled(s("body")) or filled(s("abstract")) or filled(s("abstract_en")) or filled(s("abstract_ar")) or filled(s("bibliography")) or filled(s("appendix"))
    or filled(s("abbreviations"))
    or filled(s("symbols"))
    or (not meta.is_blind and (filled(s("dedication")) or filled(s("acknowledgements"))))
  )
  let abjad(n)={
    let alphabet=("أ","ب","ج","د","هـ","و","ز","ح","ط","ي","ك","ل","م","ن","س","ع","ف","ص","ق","ر","ش","ت","ث","خ","ذ","ض","ظ","غ")
    if n>0 and n<=alphabet.len(){alphabet.at(n - 1)}else{str(n)}
  }
  let ordinals=("الأول","الثاني","الثالث","الرابع","الخامس","السادس","السابع","الثامن","التاسع","العاشر")
  let chapter-no(..ns)={
    let x=ns.pos()
    if x.len()==1{
      if ar and x.first()<=ordinals.len(){[الفصل #ordinals.at(x.first() - 1)]}
      else{[#tr([Chapter],[الفصل]) #x.first()]}
    }else{numbering("1.1",..x)}
  }
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block(width:100%,{align(center,tr([Continued],[تابع]));v(4pt)})},repeat-caption:true)
  set document(title:if filled(title){title}else{tr([Graduate Thesis],[الرسالة العلمية])},author:if filled(candidate){(candidate,)}else{()})
  let margins=(left:if ar{2cm}else{4cm},right:if ar{4cm}else{2cm},top:2cm,bottom:2cm)
  set page(paper:"a4",margin:margins,header:none,footer:none)
  set text(font:body-face,size:size,lang:lng,top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
  let centered(x,n:size,bold:false)=if filled(x){align(center,text(size:n,top-edge:n,weight:if bold{"bold"}else{"regular"},x))}
  // Protective blank leaf and invocation are unlabelled in the official preliminary sample.
  if has-body{
    pagebreak()
    v(5cm)
    align(center,text(font:("Traditional Arabic",)+latin-serif,lang:"ar",size:14pt,weight:"bold",[بسم الله الرحمن الرحيم]))
    if filled(s("verse")){
      v(5cm)
      align(center,s("verse"))
    }
    pagebreak()
  }
  {
  set text(dir:ltr)
  grid(columns:(1fr,auto,1fr),align:(start+top,center+top,end+top),column-gutter:5pt,
    {
      set text(font:english-face,lang:"en",dir:ltr,size:10pt,top-edge:10pt)
      [Kingdom of Saudi Arabia]
      linebreak()
      [Ministry of Education]
      linebreak()
      [Princess Nourah bint Abdulrahman University]
      if filled(if ar{get("college_other")}else{get("college")}){linebreak();if ar{get("college_other")}else{get("college")}}
      if filled(if ar{get("department_other")}else{get("department")}){linebreak();if ar{get("department_other")}else{get("department")}}
    },
    if named and filled(s("emblem")){{show figure:it=>it.body;block(width:25mm,s("emblem"))}}else{box(width:22mm)},
    {
      set text(font:arabic-face,lang:"ar",dir:rtl,size:12pt,top-edge:12pt)
      [المملكة العربية السعودية]
      linebreak()
      [وزارة التعليم]
      linebreak()
      [جامعة الأميرة نورة بنت عبدالرحمن]
      if filled(if ar{get("college")}else{get("college_other")}){linebreak();if ar{get("college")}else{get("college_other")}}
      if filled(if ar{get("department")}else{get("department_other")}){linebreak();if ar{get("department")}else{get("department_other")}}
    })
  }
  v(2fr)
  centered(title,n:if ar{24pt}else{20pt},bold:true)
  let second-title=if ar{get("title_en")}else{get("title_ar")}
  if filled(second-title){
    {
      set text(lang:if ar{"en"}else{"ar"},dir:if ar{ltr}else{rtl},font:if ar{english-face}else{arabic-face})
      centered(second-title,n:if ar{20pt}else{24pt},bold:true)
    }
  }
  v(1fr)
  if filled(candidate){
    centered(tr([Prepared by],[إعداد]),n:14pt)
    centered(candidate,n:18pt,bold:true)
    if filled(get("author_other")){centered(get("author_other"),n:14pt,bold:true)}
  }
  v(1fr)
  centered(if ar{[رسالة مقدمة لنيل درجة #degree-ar #if filled(get("program")){[ في #get("program")]}]}else{[A thesis submitted for the #degree-en #if filled(get("program")){[ in #get("program")]}]},n:18pt,bold:true)
  if filled(get("program_other")){centered(get("program_other"),n:14pt)}
  v(1fr)
  if named and filled(get("supervisor")){
    centered(tr([Supervised by],[إشراف]),n:14pt)
    centered(get("supervisor"),n:18pt,bold:true)
    centered(get("supervisor_other"),n:14pt)
    centered(get("co_supervisor"),n:14pt)
  }
  v(1fr)
  centered(get("hijri_year"),n:14pt)
  centered(get("submitted"),n:14pt)
  v(12pt)
  if has-body{
    pagebreak()
    set heading(numbering:none)
    show heading:set text(weight:"bold",size:20pt)
    show heading:set par(first-line-indent:0pt,justify:false)
    show heading:set block(above:14pt,below:14pt,sticky:true)
    centered(tr([Approval of Thesis],[إجازة الرسالة العلمية]),n:20pt,bold:true)
    v(24pt)
    centered(title,n:18pt,bold:true)
    if filled(candidate){centered(candidate,n:16pt)}
    v(24pt)
    if named{
      table(columns:(2fr,1.1fr,1fr,1fr),align:start+top,inset:(x:5pt,top:5pt,bottom:7pt),
        table.header(tr([Name],[الاسم]),tr([Role],[الصفة]),tr([Academic rank],[الرتبة العلمية]),tr([Signature],[التوقيع])),
        ..range(1,5).filter(i=>filled(get("examiner_"+str(i)))).map(i=>(get("examiner_"+str(i)),if i==1{tr([Supervisor and chair],[مشرفاً ومقرراً])}else{tr([Member],[عضو])},get("examiner_"+str(i)+"_rank"),[])).flatten())
    }
    if filled(get("approved")){v(24pt);centered(get("approved"))}
    counter(page).update(3)
    pagebreak()
    set page(numbering:if ar{abjad}else{"I"},header:context align(if ar{left}else{right},if ar{abjad(counter(page).get().first())}else{numbering("I",counter(page).get().first())}),header-ascent:10mm,footer:none)
    let front(h,c,listed:true)={
      pagebreak(weak:true)
      v(2cm)
      {show heading.where(level:1):set align(center);heading(numbering:none,outlined:listed,h)}
      set par(first-line-indent:0pt,justify:true,leading:lead,spacing:lead)
      c
    }
    if named and filled(s("dedication")){front(tr([Dedication],[الإهداء]),s("dedication"))}
    if named and filled(s("acknowledgements")){front(tr([Acknowledgments],[الشكر والتقدير]),s("acknowledgements"))}
    if filled(if ar and filled(s("abstract")){s("abstract")}else{s("abstract_ar")}) {
      set text(font:arabic-face,lang:"ar",dir:rtl,size:16pt)
      front([المستخلص],{
        let a=if ar and filled(s("abstract")){s("abstract")}else{s("abstract_ar")}
        if filled(a){set par(leading:0pt,spacing:0pt,first-line-indent:(amount:1cm,all:true));a;if ar and filled(s("abstract")) and filled(s("abstract_ar")){parbreak();s("abstract_ar")}}
      })
    }
    if filled(if ar{s("abstract_en")}else{s("abstract")}) {
      set text(font:english-face,lang:"en",dir:ltr,size:14pt)
      front([Abstract],{
        let a=if ar{s("abstract_en")}else{s("abstract")}
        if filled(a){set par(leading:0pt,spacing:0pt,first-line-indent:(amount:1cm,all:true));a}
      })
    }
    let toc()={
      set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:6pt)
      outline(title:none,depth:4,target:heading.where(outlined:true))
    }
    if not ar{front([Table of Contents],toc(),listed:false)}
    context{
      if query(figure.where(kind:table)).len()>0{front(tr([List of Tables],[قائمة الجداول]),outline(title:none,target:figure.where(kind:table)))}
      if query(figure.where(kind:image)).len()>0{front(tr([List of Figures],[قائمة الأشكال]),outline(title:none,target:figure.where(kind:image)))}
    }
    if filled(s("symbols")){front(tr([List of Symbols],[قائمة الرموز]),s("symbols"))}
    if filled(s("abbreviations")){front(tr([Abbreviations],[قائمة الاختصارات]),s("abbreviations"))}
    pagebreak(weak:true)
    counter(page).update(1)
  }
  set page(numbering:if has-body{"1"}else{none},header:if has-body{context align(if ar{left}else{right},counter(page).display("1"))}else{none},header-ascent:10mm,footer:none)
  set text(font:body-face,lang:lng,size:size,top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:1cm,all:true),justify:true,leading:lead,spacing:lead)
  set heading(numbering:chapter-no)
  show heading:set text(weight:"bold",size:size)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead+size*.6,below:lead,sticky:true)
  show heading.where(level:1):it=>{
    pagebreak(weak:true)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    align(center,text(size:size+2pt,it))
  }
  set figure(numbering:n=>numbering("1.1",counter(heading).get().first(),n),gap:8pt)
  set math.equation(numbering:n=>[(#numbering("1.1",counter(heading).get().first(),n))])
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:0pt)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set text(size:if ar{16pt}else{12pt})
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set text(size:if ar{20pt}else{14pt})
  show figure.caption:set text(weight:"bold")
  set table(align:start+top,inset:(x:4pt,top:4pt,bottom:7pt))
  show table:set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:0pt)
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
  counter(heading).update(0)
  if filled(s("body")){s("body")}
  if filled(s("bibliography")){
    pagebreak(weak:true)
    {show heading.where(level:1):set align(center);heading(numbering:none,tr([References],[المراجع]))}
    set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:0pt)
    render-bib(s("bibliography"),hanging-indent:1cm)
  }
  if filled(s("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1.1",supplement:tr([Appendix],[ملحق]))
    set figure(numbering:n=>[#counter(heading).display("A").#n])
    set math.equation(numbering:n=>[(#counter(heading).display("A").#n)])
    s("appendix")
  }
  if ar and has-body{
    pagebreak(weak:true)
    {show heading.where(level:1):set align(center);heading(numbering:none,outlined:false,[فهرس المحتويات])}
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:6pt)
    outline(title:none,depth:4,target:heading.where(outlined:true))
  }
}
