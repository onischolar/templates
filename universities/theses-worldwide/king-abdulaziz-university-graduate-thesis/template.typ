#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let p(k,d:"")=meta.at(k,default:d)
  let slot(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let combined(a,b)=if has(a) and has(b) and a!=b{a+parbreak()+b}else if has(a){a}else{b}
  let ar=str(p("lang",d:"ar-SA")).starts-with("ar")
  let lng=if ar{"ar"}else{"en"}
  let tr(e,a)=if ar{a}else{e}
  let named=not meta.is_blind
  let candidate=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let phd=p("degree",d:"masters")=="phd"
  let af=("Sakkal Majalla",)+latin-serif
  let face=if ar{af}else{latin-serif}
  let bs=if ar{16pt}else{12pt}
  let lead=bs*.15
  let degree=if phd{tr([Doctor of Philosophy],[الدكتوراه])}else{tr([Master’s degree],[الماجستير])}
  let full= (
    has(slot("body")) or has(slot("abstract")) or has(slot("abstract_ar")) or has(slot("abstract_en")) or has(slot("bibliography")) or has(slot("appendix"))
    or has(slot("symbols"))
    or (not meta.is_blind and (has(slot("dedication")) or has(slot("acknowledgements"))))
  )
  let abjad(n)={
    let letters=("أ","ب","ت","ث","ج","ح","خ","د","ذ","ر","ز","س","ش","ص","ض","ط","ظ","ع","غ","ف","ق","ك","ل","م","ن","هـ","و","ي")
    if n<=0{""}else if n<=letters.len(){letters.at(n - 1)}else{str(n)}
  }
  show:oni-academic-defaults.with(continued:(i,last)=>if i>0{block(width:100%,{align(center,tr([Continued],[تابع]));v(4pt)})},repeat-caption:true)
  set document(title:if has(meta.title){meta.title}else{tr([Graduate thesis],[الرسالة العلمية])},author:if has(candidate){(candidate,)}else{()})
  set page(paper:"a4",margin:(left:if ar{25mm}else{30mm},right:if ar{30mm}else{25mm},top:25mm,bottom:25mm),footer:none,header:none)
  set text(lang:lng,font:face,size:bs,top-edge:bs,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
  let central(c,s:bs)=if has(c){align(center,text(size:s,top-edge:s,weight:"bold",c))}
  let title-block(s)=central(meta.title,s:s)
  let person(s)=if has(candidate){central(tr([By],[إعداد]),s:s);central(candidate,s:s)}
  let degree-block(s)={
    central(tr([A thesis submitted for the requirements of the degree of #degree],[رسالة مقدمة لاستكمال متطلبات الحصول على درجة #degree]),s:s)
    if has(p("program")){central(p("program"),s:s)}
    if has(p("department")){central(p("department"),s:s)}
  }
  let cover(outer:false)={
    let name-s=if ar{20pt}else if outer{16pt}else{14pt}
    let desc-s=if ar{16pt}else if outer{16pt}else{12pt}
    set par(leading:2pt,spacing:2pt)
    if outer and named and has(slot("emblem")){
      align(end,block(width:24mm,{show figure:it=>it.body;slot("emblem")}))
    }
    v(20mm)
    title-block(if ar{24pt}else{20pt})
    v(1fr)
    person(name-s)
    v(1fr)
    degree-block(desc-s)
    v(1fr)
    if named and (has(p("supervisor")) or has(p("co_supervisor"))){
      central(tr([Supervised By],[إشراف]),s:name-s)
      central(p("supervisor"),s:name-s)
      central(p("co_supervisor"),s:name-s)
    }
    v(1fr)
    if has(p("college")){central(p("college"))}
    central(tr([KING ABDULAZIZ UNIVERSITY],[جامعة الملك عبدالعزيز]))
    central(tr([SAUDI ARABIA],[المملكة العربية السعودية]))
    central([#p("hijri_year") #p("submitted")])
    v(4mm)
  }
  cover(outer:true)
  if full{
    pagebreak()
    align(center+horizon,text(font:af,lang:"ar",size:28pt,[بسم الله الرحمن الرحيم]))
    pagebreak()
    cover()
    pagebreak()
    v(20mm)
    title-block(if ar{24pt}else{20pt})
    v(1fr)
    person(if ar{20pt}else{16pt})
    v(1fr)
    central(tr([This thesis has been approved and accepted in partial fulfillment of the requirements for the degree of #degree],[رسالة مقدمة لاستكمال متطلبات الحصول على درجة #degree]),s:bs)
    if has(p("program")){central(p("program"))}
    v(1fr)
    central(tr([EXAMINATION COMMITTEE],[أعضاء لجنة المناقشة]))
    v(8pt)
    if named{
      let roles=if ar{([مشرف رئيس],[مشرف مشارك],[مشرف خارجي],[مشرف داخلي])}else{([Internal Examiner],[External Examiner],[Co-Advisor],[Advisor])}
      let rows=range(1,5).map(i=>(
        roles.at(i - 1),p("examiner_"+str(i)),p("examiner_"+str(i)+"_rank"),p("examiner_"+str(i)+"_affiliation"),line(length:100%,stroke:.5pt)
      )).flatten()
      set text(size:if ar{12pt}else{10pt})
      table(columns:(1.1fr,1.5fr,1fr,1.3fr,0.8fr),stroke:.5pt,inset:(x:3pt,y:5pt),align:start+top,
        table.header([],tr([Name],[الاسم]),tr([Rank],[المرتبة العلمية]),tr([Field],[التخصص]),tr([Signature],[التوقيع])),..rows)
    }
    v(1fr)
    pagebreak()
    counter(page).update(1)
    set page(numbering:if ar{abjad}else{"I"},footer:context align(center,if ar{abjad(counter(page).get().first())}else{counter(page).display("I")}),footer-descent:11mm)
    set heading(numbering:none)
    show heading:set text(weight:"bold",size:if ar{20pt}else{16pt})
    show heading:set par(first-line-indent:0pt,justify:false)
    show heading:set block(above:lead+6pt,below:lead)
    let front(h,c,offset:15mm,gap:25mm)={
      pagebreak(weak:true)
      v(offset)
      {show heading:set align(center);heading(numbering:none,h)}
      v(gap)
      c
    }
    front(tr([Copyright],[حقوق النشر]),if has(slot("copyright")){slot("copyright")}else{tr([The university reserves all rights. Reproduction, transmission or translation requires prior written permission from the author or the relevant academic department. The thesis must be cited when used. Include this notice with additional copies.],[جميع الحقوق محفوظة للجامعة. لا يجوز نسخ الرسالة أو نقلها أو ترجمتها دون إذن كتابي مسبق من المؤلف أو القسم العلمي، مع توثيق الاقتباس منها. ترفق هذه الصفحة بالنسخ الإضافية.])},offset:25mm,gap:62mm)
    if named and has(slot("dedication")){front(tr([Dedication],[الإهداء]),slot("dedication"),gap:15mm)}
    if named and has(slot("acknowledgements")){front(tr([Acknowledgement],[شكر وتقدير]),slot("acknowledgements"),gap:15mm)}
    let arabic-abstract=if ar{combined(slot("abstract"),slot("abstract_ar"))}else{slot("abstract_ar")}
    if has(arabic-abstract) or has(if ar{p("keywords")}else{p("keywords_ar")}) {
      set text(font:af,lang:"ar",dir:rtl,size:16pt,top-edge:16pt)
      set par(first-line-indent:(amount:1cm,all:true),justify:true,leading:3pt,spacing:3pt)
      front([المستخلص],{arabic-abstract;let kw=if ar{p("keywords")}else{p("keywords_ar")};if has(kw){v(1fr);[الكلمات المفتاحية: #kw]}},gap:15mm)
    }
    if has(if ar{slot("abstract_en")}else{combined(slot("abstract"),slot("abstract_en"))}) or has(if ar{p("keywords_en")}else{p("keywords")}) {
      set text(font:latin-serif,lang:"en",dir:ltr,size:12pt,top-edge:12pt)
      set par(first-line-indent:(amount:1cm,all:true),justify:true,leading:2pt,spacing:2pt)
      front([Abstract],{if ar{slot("abstract_en")}else{combined(slot("abstract"),slot("abstract_en"))};let kw=if ar{p("keywords_en")}else{p("keywords")};if has(kw){v(1fr);[Key words: #kw]}},gap:15mm)
    }
    if not ar{front([TABLE OF CONTENTS],outline(title:none,depth:4,target:heading.where(outlined:true)))}
    context{
      if query(figure.where(kind:table)).len()>0{front(tr([LIST OF TABLES],[قائمة الجداول]),outline(title:none,target:figure.where(kind:table)))}
      if query(figure.where(kind:image)).len()>0{front(tr([LIST OF FIGURES],[قائمة الأشكال]),outline(title:none,target:figure.where(kind:image)))}
    }
    if has(slot("symbols")){front(tr([LIST OF SYMBOLS],[قائمة الرموز]),slot("symbols"))}
    pagebreak(weak:true)
    counter(page).update(1)
  }
  set page(numbering:if full{"1"}else{none},footer:if full{context align(center,counter(page).display("1"))}else{none},footer-descent:11mm)
  set text(font:face,lang:lng,size:bs,top-edge:bs,bottom-edge:0pt)
  set par(first-line-indent:(amount:1cm,all:true),justify:true,leading:lead,spacing:lead)
  let ordinal=("الأول","الثاني","الثالث","الرابع","الخامس","السادس","السابع","الثامن","التاسع","العاشر")
  let chap(..nums)={
    let n=nums.pos()
    if n.len()==1{if ar and n.first()<=ordinal.len(){[الفصل #ordinal.at(n.first() - 1)]}else{[Chapter #numbering("I",n.first())]}}
    else{numbering("1.1",..n)}
  }
  set heading(numbering:chap)
  show heading:set text(weight:"bold",size:bs,top-edge:bs)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead+bs*.5,below:lead,sticky:true)
  show heading.where(level:1):it=>{
    pagebreak(weak:true)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    v(15mm)
    if it.numbering==none{
      align(center,text(size:if ar{20pt}else{14pt},it.body))
      v(15mm)
    }else if it.numbering=="A.1.1"{
      align(center,it)
      v(lead)
    }else{
      align(center,text(size:if ar{20pt}else{14pt},counter(heading).display(chap)))
      v(25mm)
      align(center,text(size:if ar{18pt}else{14pt},it.body))
      v(25mm)
    }
  }
  set figure(numbering:n=>numbering("1.1",counter(heading).get().first(),n),gap:8pt)
  set math.equation(numbering:n=>[(#numbering("1.1",counter(heading).get().first(),n))])
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:0pt)
  show figure.caption:set text(size:if ar{16pt}else{14pt},top-edge:if ar{16pt}else{14pt},weight:"bold")
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(inset:(x:4pt,top:4pt,bottom:7pt),align:start+top)
  show table:set text(size:if ar{16pt}else{14pt},top-edge:if ar{16pt}else{14pt},bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  show table.header:set text(weight:"bold")
  show footnote.entry:set text(size:12pt,top-edge:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1pt,spacing:1pt)
  counter(heading).update(0)
  if has(slot("body")){slot("body")}
  if has(slot("bibliography")){
    pagebreak(weak:true)
    {show heading.where(level:1):set align(center);heading(numbering:none,tr([References],[المراجع]))}
    set par(first-line-indent:0pt,justify:false,leading:1pt,spacing:1pt)
    render-bib(slot("bibliography"),hanging-indent:1cm)
  }
  if has(slot("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1.1",supplement:tr([Appendix],[ملحق]))
    set figure(numbering:n=>[#counter(heading).display("A").#n])
    set math.equation(numbering:n=>[(#counter(heading).display("A").#n)])
    slot("appendix")
  }
  if ar and full{
    pagebreak(weak:true)
    set heading(numbering:none)
    {show heading.where(level:1):set align(center);heading(numbering:none,[قائمة المحتويات])}
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:4pt)
    outline(title:none,depth:4,target:heading.where(outlined:true))
  }
}
