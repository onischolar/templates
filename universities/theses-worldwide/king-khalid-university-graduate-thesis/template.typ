#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let slot(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let combined(a,b)=if has(a) and has(b) and a!=b{a+parbreak()+b}else if has(a){a}else{b}
  let ar=str(get("lang",d:"ar-SA")).starts-with("ar")
  let lng=if ar{"ar"}else{"en"}
  let tr(en,ara)=if ar{ara}else{en}
  let named=not meta.is_blind
  let student=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let phd=get("degree",d:"masters")=="phd"
  let degree=if phd{tr([Doctor of Philosophy],[الدكتوراه])}else if has(get("major_degree")){get("major_degree")}else{tr([Master of Science],[الماجستير])}
  let ar-face=("Traditional Arabic",)+latin-serif
  let face=if ar{ar-face}else{latin-serif}
  let size=if ar{16pt}else{14pt}
  let lead=size*.5
  let heading-size=if ar{20pt}else{18pt}
  let sub-size=if ar{18pt}else{16pt}
  let prelim=has(slot("body")) or has(slot("abstract")) or has(slot("abstract_ar")) or has(slot("abstract_en")) or has(slot("bibliography")) or has(slot("appendix"))
  let abjad(n)={
    let names=("أ","ب","ج","د","هـ","و","ز","ح","ط","ي","ك","ل","م","ن","س","ع","ف","ص","ق","ر","ش","ت","ث","خ","ذ","ض","ظ","غ")
    if n>0 and n<=names.len(){names.at(n - 1)}else{str(n)}
  }
  let chapter(..nums)={
    let x=nums.pos()
    if x.len()==1{if ar{[الفصل #x.first()]}else{[Chapter #numbering("I",x.first()):]}}
    else{numbering("1.1",..x)}
  }
  show:oni-academic-defaults.with(continued:(i,last)=>if i>0{block(width:100%,{align(center,tr([Continued],[تابع]));v(4pt)})},repeat-caption:true)
  set document(title:if has(meta.title){meta.title}else{tr([Graduate thesis],[رسالة علمية])},author:if has(student){(student,)}else{()})
  set page(paper:"a4",margin:(left:if ar{2.5cm}else{3.5cm},right:if ar{3.5cm}else{2.5cm},top:2.5cm,bottom:2.5cm),header:none,footer:none)
  set text(font:face,lang:lng,size:size,top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  let central(x,n:size,bold:false)=if has(x){align(center,text(size:n,top-edge:n,weight:if bold{"bold"}else{"regular"},x))}
  let emblem()=if named and has(slot("emblem")){{show figure:it=>it.body;block(width:4cm,slot("emblem"))}}else{box(width:4cm,height:4cm)}
  let college-data(approval:false)={
    set text(size:if ar{16pt}else{14pt},weight:"bold")
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    if not approval{tr([KINGDOM OF SAUDI ARABIA],[المملكة العربية السعودية]);linebreak();tr([Ministry of Education],[وزارة التعليم]);linebreak()}
    tr([King Khalid University],[جامعة الملك خالد])
    if has(get("college")){linebreak();get("college")}
    if has(get("department")){linebreak();get("department")}
    if approval{
      if has(get("program")){linebreak();get("program")}
      linebreak()
      degree
    }
  }
  grid(columns:(1fr,4cm),column-gutter:12pt,align:(start+top,end+top),college-data(),emblem())
  v(2fr)
  central(meta.title,n:26pt,bold:true)
  v(1fr)
  central(if ar{[قدمت هذه الرسالة استكمالاً لمتطلبات الحصول على درجة #degree #if has(get("program")){[ في #get("program")]}]}else{[A Thesis Submitted in Partial Fulfillment of the Requirements of #degree #if has(get("program")){[ in #get("program")]}]},n:16pt,bold:true)
  v(1fr)
  if has(student){central(tr([By],[اسم الطالب/ة]),n:16pt,bold:true);central(student,n:if ar{20pt}else{18pt},bold:true)}
  v(1fr)
  if named and has(get("supervisor")){
    central(tr([Supervised by],[اسم المشرف]),n:16pt,bold:true)
    central(get("supervisor"),n:if ar{20pt}else{18pt},bold:true)
    central(get("co_supervisor"),n:16pt)
  }
  v(2fr)
  central([#get("hijri_year") #get("submitted")],n:if ar{14pt}else{16pt},bold:true)
  if prelim{
    pagebreak()
    grid(columns:(1fr,4cm),column-gutter:12pt,align:(start+top,end+top),college-data(approval:true),emblem())
    v(2fr)
    central(meta.title,n:20pt,bold:true)
    v(1fr)
    central(student,n:16pt,bold:true)
    v(1fr)
    central(tr([The Examination Committee’s approval of the last draft of the thesis (after making all suggested modifications, if any)],[إجازة أعضاء لجنة المناقشة والحكم للرسالة، بعد إجراء التعديلات المطلوبة (إن وجدت)]),n:16pt,bold:true)
    central(get("approved"),n:14pt,bold:true)
    v(1fr)
    central(tr([Committee of Examiners],[أعضاء لجنة المناقشة والحكم]),n:16pt,bold:true)
    if named{
      let cells=range(1,5).filter(i=>has(get("examiner_"+str(i)))).map(i=>(get("examiner_"+str(i)),if i==1{tr([Supervisor],[مشرف ومقرر])}else{tr([Examiner],[مناقش])},[])).flatten()
      table(columns:(2fr,1.5fr,1fr),stroke:.5pt,inset:(x:5pt,top:4pt,bottom:7pt),align:start+top,table.header(tr([Name],[الاسم]),tr([Committee of Examiners],[صفة المشاركة]),tr([Signature],[التوقيع])),..cells)
    }
    v(1fr)
    pagebreak()
    v(1fr)
    central(text(font:ar-face,lang:"ar",[بسم الله الرحمن الرحيم]),n:30pt,bold:true)
    v(1fr)
    counter(page).update(1)
    pagebreak()
    set page(numbering:if ar{abjad}else{"i"},footer:context align(center,if ar{abjad(counter(page).get().first())}else{counter(page).display("i")}),footer-descent:10mm)
    set heading(numbering:none)
    show heading:set text(size:if ar{20pt}else{16pt},weight:"bold")
    show heading:set par(first-line-indent:0pt,justify:false)
    show heading:set block(above:lead+size*.5,below:lead,sticky:true)
    let front(h,c,listed:true)={
      pagebreak(weak:true)
      v(1cm)
      {show heading.where(level:1):set align(center);heading(numbering:none,outlined:listed,h)}
      c
    }
    if named and has(slot("dedication")){front(tr([Dedication],[الإهداء]),slot("dedication"))}
    if named and has(slot("acknowledgements")){
      front(tr([Acknowledgements],[الشكر والتقدير]),{set text(size:if ar{14pt}else{12pt});set par(first-line-indent:(amount:1cm,all:true),justify:true);slot("acknowledgements")})
    }
    let arabic-abstract=if ar{combined(slot("abstract"),slot("abstract_ar"))}else{slot("abstract_ar")}
    if has(arabic-abstract) {
      set text(font:ar-face,lang:"ar",dir:rtl,size:14pt,top-edge:14pt)
      front([مستخلص الرسالة باللغة العربية],{
        set par(first-line-indent:(amount:1cm,all:true),leading:0pt,spacing:0pt,justify:true)
        arabic-abstract
      })
    }
    if has(if ar{slot("abstract_en")}else{combined(slot("abstract"),slot("abstract_en"))}) {
      set text(font:latin-serif,lang:"en",dir:ltr,size:12pt,top-edge:12pt)
      front([Abstract],{
        set par(first-line-indent:(amount:1cm,all:true),leading:0pt,spacing:0pt,justify:true)
        if ar{slot("abstract_en")}else{combined(slot("abstract"),slot("abstract_en"))}
      })
    }
    front(tr([Table of Contents],[قائمة المحتويات]),{
      set par(first-line-indent:0pt,leading:0pt,spacing:5pt,justify:false)
      outline(title:none,depth:4,target:heading.where(outlined:true))
    })
    if has(slot("symbols")){front(tr([List of Symbols and Terminology],[قائمة الرموز والمصطلحات]),slot("symbols"))}
    context{
      if query(figure.where(kind:image)).len()>0{front(tr([List of Figures],[قائمة الأشكال]),outline(title:none,target:figure.where(kind:image)))}
      if query(figure.where(kind:table)).len()>0{front(tr([List of Tables],[قائمة الجداول]),outline(title:none,target:figure.where(kind:table)))}
    }
    pagebreak(weak:true)
    counter(page).update(1)
  }
  set page(numbering:if prelim{"1"}else{none},footer:if prelim{context align(center,counter(page).display("1"))}else{none},footer-descent:10mm)
  set text(lang:lng,font:face,size:size,top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:1cm,all:true),leading:lead,spacing:lead,justify:true)
  set heading(numbering:chapter)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(size:sub-size,top-edge:sub-size,weight:"bold")
  show heading:set block(above:lead+size*.5,below:lead,sticky:true)
  show heading.where(level:1):it=>{
    pagebreak(weak:true)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    align(center,text(size:heading-size,top-edge:heading-size,it))
  }
  set figure(numbering:n=>numbering("1.1",counter(heading).get().first(),n),gap:8pt)
  set math.equation(numbering:n=>[(#numbering("1.1",counter(heading).get().first(),n))])
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:0pt)
  show figure.caption:set align(center)
  show figure.caption:set text(size:size - 2pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(inset:(x:4pt,top:4pt,bottom:7pt),align:start+top)
  show table:set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:0pt)
  show footnote.entry:set text(size:10pt,top-edge:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
  counter(heading).update(0)
  if has(slot("body")){slot("body")}
  if has(slot("bibliography")){
    pagebreak(weak:true)
    {show heading.where(level:1):set align(center);heading(numbering:none,tr([References],[المراجع]))}
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    let entries=slots.at("bib_entries",default:())
    if entries.any(e=>e.label!=none){render-bib(slot("bibliography"))}else{
    render-bib(slots.at("bib_manual",default:none))
    let arabic=entries.filter(e=>e.lang=="ar")
    let foreign=entries.filter(e=>e.lang!="ar")
    if arabic.len()>0{
      {set text(font:ar-face,lang:"ar",dir:rtl,size:16pt,top-edge:16pt)
        oni-bib-default(mode:"hanging",entries:arabic,hanging-indent:1cm)}
    }
    if foreign.len()>0{
      {set text(font:latin-serif,lang:"en",dir:ltr,size:14pt,top-edge:14pt)
        oni-bib-default(mode:"hanging",entries:foreign,hanging-indent:1cm)}
    }
    }
  }
  if has(slot("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"1.1",supplement:tr([Appendix],[ملحق]))
    show heading.where(level:1):it=>{
      pagebreak(weak:true)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      align(center,text(size:heading-size,weight:"bold",[#tr([Appendix],[ملحق]) (#counter(heading).display("1")) #it.body]))
    }
    set figure(numbering:n=>[#tr([A],[م])#counter(heading).display("1").#n])
    set math.equation(numbering:n=>[(#tr([A],[م])#counter(heading).display("1").#n)])
    slot("appendix")
  }
}
