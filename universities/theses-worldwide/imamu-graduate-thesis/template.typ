#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let slot(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let combined(a,b)=if has(a) and has(b) and a!=b{a+parbreak()+b}else if has(a){a}else{b}
  let ar=str(get("lang",d:"ar-SA")).starts-with("ar")
  let L(e,a)=if ar{a}else{e}
  let afont=("Sakkal Majalla",)+latin-serif
  let font=L(latin-serif,afont)
  let lang=L("en","ar")
  let fs=L(14pt,16pt)
  let phd=get("degree",d:"masters")=="phd"
  let divider=get("chapter_divider",d:"normal")=="divider"
  let binding=get("cover_style",d:"binding")=="binding"
  let visible=not meta.is_blind
  let author=if visible and meta.authors.len()>0{meta.authors.first().name}else{""}
  let degree=L(if phd{[Doctorate]}else{[Master’s]},if phd{[الدكتوراه]}else{[الماجستير]})
  let full= (
    has(slot("body")) or has(slot("abstract")) or has(slot("appendix")) or has(slot("bibliography")) or has(slot("vita"))
    or has(slot("abstract_ar"))
    or has(slot("abstract_en"))
    or has(slot("abbreviations"))
    or has(slot("electronic_references"))
    or has(slot("bib_manual"))
    or (not meta.is_blind and (has(slot("dedication")) or has(slot("acknowledgements"))))
  )
  let margins=(top:25mm,bottom:25mm,left:L(35mm,25mm),right:L(25mm,35mm))
  let centered(c,s,b:true)=if has(c){
    align(center,text(size:s,weight:if b{"bold"}else{"regular"},top-edge:"bounds",bottom-edge:"bounds",[#c]))
  }
  let title-size=L(20pt,24pt)
  let head-size=L(14pt,20pt)
  let candidate-size=L(18pt,20pt)
  let degree-statement=L([A thesis submitted for the requirements of the #degree degree#if has(get("program")){[ (#get("program"))]}.],[رسالة مقدمة لنيل درجة #degree#if has(get("program")){[ في تخصص #get("program")]}])
  let institution()={
    set text(font:afont,lang:"ar",dir:rtl,size:14pt,weight:"bold")
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
    [المملكة العربية السعودية]
    linebreak()
    [وزارة التعليم]
    linebreak()
    [جامعة الإمام محمد بن سعود الإسلامية]
    if has(get("college")){linebreak();get("college")}
    if has(get("department")){linebreak();get("department")}
  }
  let emblem=if visible and has(slot("emblem")){
    show figure: f=>f.body
    block(width:30mm,slot("emblem"))
  }else{box(width:30mm,height:30mm)}
  let advisors()=if visible and (has(get("advisor")) or has(get("co_supervisor"))){
    centered(L([Supervised by],[إشراف]),L(16pt,20pt))
    centered(get("advisor"),candidate-size)
    centered(get("advisor_bio"),L(14pt,16pt))
    centered(get("co_supervisor"),candidate-size)
  }
  set document(title:if has(meta.title){meta.title}else{L([Thesis],[رسالة علمية])},author:if has(author){(author,)}else{()})
  set page(paper:"a4",margin:margins,header:none,footer:none,fill:if binding{if phd{black}else{rgb("#344B21")}}else{white})
  set text(font:font,lang:lang,size:fs,top-edge:"bounds",bottom-edge:"bounds")
  set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  {
    set text(fill:if binding{rgb("#E5C66D")}else{black})
    {
      set text(dir:ltr)
      grid(columns:(30mm,1fr),column-gutter:12pt,align:(left+top,right+top),emblem,
        if ar{institution()}else{
          set text(size:14pt,weight:"bold")
          set align(right)
          [Kingdom of Saudi Arabia]
          linebreak()
          [Ministry of Education]
          linebreak()
          [Imam Mohammad Ibn Saud Islamic University]
          if has(get("college")){linebreak();get("college")}
          if has(get("department")){linebreak();get("department")}
        })
    }
    v(1fr)
    centered(meta.title,title-size)
    centered(get("subtitle"),L(18pt,22pt))
    v(1fr)
    centered(degree-statement,L(16pt,20pt))
    v(1fr)
    if has(author){centered(L([By],[إعداد]),L(16pt,20pt));centered(author,candidate-size)}
    v(1fr)
    advisors()
    v(1fr)
    centered(get("date"),L(14pt,18pt))
    v(12mm)
  }
  if full{
    pagebreak(weak:true)
    set page(fill:white)
    {
      set text(font:afont,lang:"ar",dir:rtl,size:30pt,weight:"bold")
      align(center+horizon,if has(slot("basmala")){slot("basmala")}else{[بسم الله الرحمن الرحيم]})
    }
    pagebreak(weak:true)
    {
      set text(fill:rgb("#765C1B"))
      v(24mm)
      centered(meta.title,title-size)
      centered(get("subtitle"),L(18pt,22pt))
      v(1fr)
      if has(author){centered(L([By],[إعداد]),L(16pt,20pt));centered(author,candidate-size)}
      v(1fr)
      centered(degree-statement,L(16pt,20pt))
      v(1fr)
      advisors()
      v(1fr)
      centered(get("college"),L(18pt,20pt))
      centered(get("department"),L(14pt,16pt))
      centered(L([Imam Mohammad Ibn Saud Islamic University],[جامعة الإمام محمد بن سعود الإسلامية]),L(18pt,20pt))
      centered(L([Saudi Arabia],[المملكة العربية السعودية]),L(14pt,16pt))
      centered(get("date"),L(14pt,18pt))
      v(12mm)
    }
    pagebreak(weak:true)
    {
      v(18mm)
      centered(meta.title,title-size)
      v(1fr)
      if has(author){centered(L([By],[إعداد]),L(16pt,20pt));centered(author,candidate-size)}
      v(1fr)
      centered(L([Thesis submitted in fulfilment of the requirements of the degree of #degree],[رسالة مقدمة لاستكمال متطلبات الحصول على درجة #degree]),L(14pt,20pt))
      if visible and has(get("approved")){centered(get("approved"),L(12pt,16pt))}
      v(12pt)
      centered(L([EXAMINATION COMMITTEE],[أعضاء لجنة المناقشة]),L(12pt,18pt))
      let rows=if visible{str(get("committee")).split("\n").filter(x=>x!="")}else{()}
      let roles=L(([Internal examiner],[External examiner],[Co-supervisor],[Supervisor]),([مناقش داخلي],[مناقش خارجي],[مشرف مساعد],[مشرف رئيس]))
      table(columns:(1.1fr,1.6fr,1.1fr,1fr,22mm),stroke:.5pt,inset:(x:3pt,top:4pt,bottom:8pt),align:start+top,
        table.header(..L(([],[Name],[Rank],[Field],[Signature]),([],[الاسم],[الدرجة العلمية],[التخصص],[التوقيع])).map(strong)),
        ..range(calc.max(4,rows.len())).map(i=>{
          let row=rows.at(i,default:"").split(regex("[ \t]*\\|[ \t]*"))
          (roles.at(i,default:[]),row.at(0,default:""),row.at(1,default:""),row.at(2,default:""),box(height:10mm))
        }).flatten()
      )
      v(14mm)
    }
    pagebreak(weak:true)
    {
      v(25mm)
      centered(L([Copyright],[حقوق النشر]),head-size)
      v(1fr)
      if has(slot("copyright")){slot("copyright")}else{
        L([All rights reserved. No part of this thesis may be reproduced or transmitted without the prior permission of the author and the competent department of the University.],[جميع الحقوق محفوظة. لا يجوز إعادة نشر هذه الرسالة أو نقلها دون إذن مسبق من الباحث والقسم المختص في الجامعة.])
      }
      v(2fr)
    }
    if visible and has(slot("dedication")){
      pagebreak(weak:true)
      align(center+horizon,block(width:100%,{
        centered(L([Dedicated to],[إهداء]),head-size)
        v(14pt)
        slot("dedication")
      }))
    }
    pagebreak(weak:true)
    counter(page).update(1)
    let abjad=("أ","ب","ج","د","هـ","و","ز","ح","ط","ي","ك","ل","م","ن","س","ع","ف","ص","ق","ر","ش","ت","ث","خ","ذ","ض","ظ","غ")
    let frontnum(n)=if ar{abjad.at(n - 1,default:str(n))}else{numbering("i",n)}
    set page(numbering:frontnum,footer:context{align(center,move(dx:L(-5mm,5mm),text(size:fs,frontnum(counter(page).get().first()))))},footer-descent:8mm)
    set heading(numbering:none)
    show heading:set text(weight:"bold",size:head-size)
    show heading:set align(center)
    show heading:set block(above:0pt,below:15pt)
    let front(h,c,listed:true)={
      pagebreak(weak:true)
      v(25mm)
      heading(outlined:listed,h)
      c
    }
    if visible and has(slot("acknowledgements")){
      front(L([Acknowledgement],[شكر وتقدير]),slot("acknowledgements"))
    }
    let abstract(a,c)={
      set text(font:if a{afont}else{latin-serif},lang:if a{"ar"}else{"en"},dir:if a{rtl}else{ltr},size:if a{16pt}else{12pt},top-edge:"bounds",bottom-edge:"bounds")
      set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:8pt)
      set align(start)
      let kw=if a==ar{get("keywords")}else if a{get("keywords_ar")}else{get("keywords_en")}
      c
      if has(kw){v(14pt);strong(if a{[الكلمات المفتاحية:]}else{[Key Words: ]});kw}
    }
    if ar{
      let primary=combined(slot("abstract"),slot("abstract_ar"))
      if has(primary){front(text(font:afont,lang:"ar",dir:rtl,[مستخلص الرسالة]),abstract(true,primary))}
      if has(slot("abstract_en")){front(text(font:latin-serif,lang:"en",dir:ltr,[Abstract]),abstract(false,slot("abstract_en")))}
    }else{
      if has(slot("abstract_ar")){front(text(font:afont,lang:"ar",dir:rtl,[مستخلص الرسالة]),abstract(true,slot("abstract_ar")))}
      let primary=combined(slot("abstract"),slot("abstract_en"))
      if has(primary){front(text(font:latin-serif,lang:"en",dir:ltr,[Abstract]),abstract(false,primary))}
    }
    context{
      if query(heading.where(outlined:true)).len()>0{
        front(L([TABLE OF CONTENTS],[قائمة المحتويات]),outline(title:none,depth:4),listed:false)
      }
      if query(figure.where(kind:table)).len()>0{
        front(L([LIST OF TABLES],[قائمة الجداول]),outline(title:none,target:figure.where(kind:table)))
      }
      if query(figure.where(kind:image)).len()>0{
        front(L([LIST OF FIGURES],[قائمة الأشكال]),outline(title:none,target:figure.where(kind:image)))
      }
    }
    if has(slot("abbreviations")){front(L([LIST OF SYMBOLS AND TERMINOLOGY],[قائمة الرموز والمصطلحات]),{set table(stroke:none,inset:(x:5pt,top:4pt,bottom:7pt));slot("abbreviations")})}
    pagebreak(weak:true)
    counter(page).update(1)
  }
  set page(fill:white,numbering:if full{"1"}else{none},footer:if full{context{
    let on-divider=divider and query(heading.where(level:1)).any(h=>h.numbering!=none and h.location().page()==here().page())
    if not on-divider{align(center,move(dx:L(-5mm,5mm),text(size:fs,counter(page).display("1"))))}
  }}else{none},footer-descent:8mm)
  show:oni-academic-defaults
  let lead=1cm - fs
  set text(font:font,lang:lang,size:fs,top-edge:fs,bottom-edge:0pt)
  set par(first-line-indent:(amount:10mm,all:true),justify:true,leading:lead,spacing:lead)
  set heading(numbering:(..ns)=>{
    let nums=ns.pos()
    if nums.len()==1{L([Chapter #numbering("I",..nums)],[الفصل #numbering("1",..nums)])}else{numbering("1.1",..nums)}
  })
  show heading:set text(weight:"bold",size:L(12pt,16pt))
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1):set text(size:L(16pt,20pt))
  show heading.where(level:1):h=>{
    pagebreak(weak:true)
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    if divider and h.numbering!=none{align(center+horizon,h);pagebreak(weak:true)}
    else{align(center,h)}
  }
  let index(n)=if ar{numbering("1-1",n,counter(heading).get().first())}else{numbering("1-1",counter(heading).get().first(),n)}
  set figure(gap:L(14pt,8pt),numbering:n=>text(dir:ltr,index(n)))
  set math.equation(numbering:n=>text(dir:ltr,[(#index(n))]))
  show figure.caption:set text(size:L(12pt,14pt),weight:"bold")
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(gap:L(14pt,14pt))
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(inset:(x:4pt,top:4pt,bottom:8pt),align:start+top)
  show table:set text(size:L(12pt,14pt))
  show table:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  counter(heading).update(0)
  slot("body")
  if has(slot("bibliography")) or has(slot("electronic_references")){
    heading(numbering:none,L([LIST OF REFERENCES],[قائمة المراجع]))
    let es=slots.bib_entries
    set text(size:L(12pt,14pt))
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:8pt)
    if es.len()>0 and es.all(e=>e.label==none) and es.any(e=>e.lang=="ar") and es.any(e=>e.lang!="ar"){
      heading(level:2,numbering:none,L([Arabic References],[المراجع العربية]))
      slot("bib_manual")
      oni-bib-default(mode:"hanging",hanging-indent:10mm,leading:4pt,entry-spacing:8pt,entries:es.filter(e=>e.lang=="ar"))
      heading(level:2,numbering:none,L([Foreign References],[المراجع الأجنبية]))
      oni-bib-default(mode:"hanging",hanging-indent:10mm,leading:4pt,entry-spacing:8pt,entries:es.filter(e=>e.lang!="ar"))
    }else{render-bib(slot("bibliography"),hanging-indent:10mm,leading:4pt,entry-spacing:8pt)}
    if has(slot("electronic_references")){
      heading(level:2,numbering:none,L([Electronic References and Software],[المراجع الإلكترونية والبرمجيات]))
      slot("electronic_references")
    }
  }
  if has(slot("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:L([Appendix],[ملحق]))
    set figure(numbering:n=>[#counter(heading).display("A")-#n])
    set math.equation(numbering:n=>[(#counter(heading).display("A")-#n)])
    slot("appendix")
  }
  if visible and has(slot("vita")){
    heading(numbering:none,supplement:auto,L([Curriculum Vitae],[السيرة الذاتية]))
    slot("vita")
  }
}
