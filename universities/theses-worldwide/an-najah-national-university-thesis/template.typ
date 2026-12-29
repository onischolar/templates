#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  let ar=meta.lang_code=="ar"
  let face(a)=if a{("Simplified Arabic",)+latin-serif}else{latin-serif}
  let tr(en,a)=if ar{a}else{en}
  let continued=tr("Continued","يتبع")
  show: oni-academic-defaults.with(continued:(none,continued,continued),repeat-caption:true,table-align:if ar{right}else{left})
  show: oni-figures.with(layout:q=>{
    if q.above{
      q.words
      q.captions
      q.body
      if q.note!=none{block(above:0pt,below:12pt,align(if ar{right}else{left},text(size:9pt,q.note)))}
    }else{
      q.body
      if q.note!=none{block(width:100%,align(if ar{right}else{left},[#q.captions #text(size:9pt,q.note)]))}else{q.captions}
    }
    q.footnotes
  })
  let p(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let author=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let doctor=p("degree",default:"master")=="doctor"
  let size=if ar{13pt}else{12pt}
  let lead=size*.5
  let abjad=("أ","ب","ج","د","هـ","و","ز","ح","ط","ي","ك","ل","م","ن","س","ع","ف","ص","ق","ر","ش","ت","ث","خ","ذ","ض","ظ","غ")
  let ab(n)=abjad.at(calc.rem(n - 1,abjad.len()))
  let prelim(..ns)=if ar{ab(ns.pos().first())}else{numbering("I",ns.pos().first())}
  let margin(a)=(top:2.5cm,bottom:2.5cm,left:if a{2.5cm}else{3.5cm},right:if a{3.5cm}else{2.5cm})
  set document(title:meta.title,author:if has(author){(author,)}else{()})
  set text(font:face(ar),lang:if ar{"ar"}else{"en"},dir:if ar{rtl}else{ltr},size:size,fill:black,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:margin(ar),numbering:none)
  set par(first-line-indent:0pt,leading:lead,spacing:lead+12pt,justify:false)
  set align(if ar{right}else{left})
  let cl(c,bold:false)=block(width:100%,align(center,text(weight:if bold{"bold"}else{"regular"},c)))
  let cover(a,other:false)={
    set text(font:face(a),lang:if a{"ar"}else{"en"},dir:if a{rtl}else{ltr},size:if a{13pt}else{12pt})
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    let logo=s(if a{"logo-ar"}else{"logo-en"})
    if has(logo){
      show image:set image(alt:if a{"شعار جامعة النجاح الوطنية"}else{"An-Najah National University emblem"})
      show figure.where(kind:image):set figure(outlined:false,numbering:none)
      show figure.where(kind:image):it=>{
        let parts=oni-parts(it)
        if parts==none{it}else{parts.body}
      }
      cl(logo)
    }
    cl(if a{"جامعة النجاح الوطنية"}else{"An-Najah National University"},bold:true)
    cl(if a{"كلية الدراسات العليا"}else{"Faculty of Graduate Studies"},bold:true)
    v(1fr)
    cl(if other{p("title_other")}else{meta.title},bold:true)
    v(24pt)
    if named{cl(if other{p("author_other")}else{author})}
    v(22pt)
    if named and has(if other{p("supervisors_other")}else{p("supervisors")}){
      cl(if a{"إشراف"}else{"Supervised by"})
      cl(if other{p("supervisors_other")}else{p("supervisors")})
    }
    v(1fr)
    let prog=if other{p("program_other")}else{p("program")}
    if a{
      cl([قدمت هذه #if doctor{[الأطروحة]}else{[الرسالة]} استكمالاً لمتطلبات الحصول على درجة #if doctor{[الدكتوراه]}else{[الماجستير]} في #prog، من كلية الدراسات العليا، في جامعة النجاح الوطنية، نابلس - فلسطين.])
    }else{
      cl([This #if doctor{[Dissertation]}else{[Thesis]} is Submitted in Partial Fulfillment of the Requirements for the Degree of #if doctor{[PhD]}else{[Master]} #prog, Faculty of Graduate Studies, An-Najah National University, Nablus – Palestine.])
    }
    v(25pt)
    if has(p("year")){cl(p("year"),bold:true)}
  }
  cover(ar)
  pagebreak()
  set page(numbering:prelim,number-align:center+bottom,footer:context align(center,text(font:latin-serif,size:11pt,prelim(counter(page).get().first()))))
  counter(page).update(2)
  set heading(numbering:none,supplement:tr([Chapter],[الفصل]))
  show heading:set text(size:if ar{15pt}else{14pt},weight:"bold")
  show heading:set block(sticky:true,above:0pt,below:12pt)
  show heading:set align(if ar{right}else{left})
  show heading.where(level:2):set text(size:if ar{14pt}else{13pt})
  show heading.where(level:2):set block(above:lead+12pt,below:12pt)
  show heading.where(level:3):set text(size:size)
  show heading.where(level:3):set block(above:lead+12pt,below:6pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:size)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set block(above:lead+12pt,below:6pt)
  let front(title,body,listed:true)={
    pagebreak(weak:true)
    heading(numbering:none,outlined:listed,title)
    body
  }
  if named{
    front(tr("Approval Page","إجازة الرسالة"),{
      cl(meta.title,bold:true)
      cl(author)
      if has(s("approval")){s("approval")}else{
        tr([This page is reserved for the examination committee’s official approval and signatures.],[تخصص هذه الصفحة لإجازة الرسالة وتوقيع أعضاء لجنة المناقشة.])
        for who in (p("supervisors"),p("examiner1"),p("examiner2"),p("examiner3")).filter(has){
          v(20pt)
          grid(columns:(1fr,42mm),align:if ar{right+top}else{left+top},who,line(length:40mm,stroke:.5pt))
        }
        if has(p("defence_date")){[#tr("Date:","التاريخ:") #p("defence_date")]}
      }
    })
    if not doctor and has(s("publication-acceptance")) {
      block(width:100%,above:6pt,below:6pt,tr([Publication acceptance belongs to the doctoral thesis. Select the doctoral degree when applicable.],[وثيقة قبول النشر خاصة بأطروحة الدكتوراه. اختر درجة الدكتوراه عند انطباقها.]))
    }
    if doctor and has(s("publication-acceptance")){front(tr("Publication Acceptance","قبول نشر البحث"),s("publication-acceptance"))}
    if has(s("dedication")){front(tr("Dedication","الإهداء"),s("dedication"))}
    if has(s("acknowledgements")){front(tr("Acknowledgments","الشكر"),s("acknowledgements"))}
    front(tr("Declaration","الإقرار"),{
      if has(s("declaration")){s("declaration")}else{tr([I declare that this work is my own and that the sources used are acknowledged.],[أقر بأن هذا العمل من جهدي وأنني وثقت المصادر التي استخدمتها.])}
      v(35pt)
      block(width:100%,align(if ar{left}else{right},[#line(length:45mm,stroke:.5pt) #linebreak() #author]))
    })
  }
  let f=tr([Figure],[شكل])
  let tb=tr([Table],[جدول])
  show figure.where(kind:image):set figure(supplement:f,numbering:"1")
  show figure.where(kind:table):set figure(supplement:tb,numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:h(.35em))
  show figure.caption:it=>block(width:100%,sticky:it.position==top,above:0pt,below:0pt,{
    set text(size:11pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    align(if ar{right}else{left},[#if it.numbering!=none{strong([#it.supplement #it.counter.display(it.numbering)])} #emph(it.body)])
  })
  show table:set text(size:11pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set table(align:if ar{right+top}else{left+top})
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)",supplement:tr([Equation],[معادلة]))
  context{
    if query(heading.where(outlined:true)).len()>0{front(tr("List of Contents","قائمة المحتويات"),outline(title:none,depth:3,indent:1em),listed:false)}
    let tables=selector(figure.where(kind:table)).before(<najah-appendix>)
    if query(tables).len()>0{front(tr("List of Tables","قائمة الجداول"),outline(title:none,target:tables))}
    let images=selector(figure.where(kind:image,outlined:true)).before(<najah-appendix>)
    if query(images).len()>0{front(tr("List of Figures","قائمة الأشكال"),outline(title:none,target:images))}
  }
  if has(s("abbreviations")){front(tr("List of Abbreviations","قائمة الاختصارات والرموز"),s("abbreviations"))}
  context{
    let appheads=selector(heading.where(level:1)).after(<najah-app-heads>).before(<najah-end-appendix>)
    if has(s("appendix")) and query(appheads).len()>0{front(tr("Appendices","قائمة الملاحق"),outline(title:none,target:appheads,depth:1),listed:false)}
  }
  let abs(body,a,other:false)={
    set text(font:face(a),lang:if a{"ar"}else{"en"},dir:if a{rtl}else{ltr},size:if a{13pt}else{12pt})
    set align(if a{right}else{left})
    show heading:set align(if a{right}else{left})
    show heading:set text(size:if a{15pt}else{14pt})
    set par(leading:if a{6.5pt}else{6pt},spacing:18pt,first-line-indent:0pt)
    heading(numbering:none,outlined:not other,if a{[الملخص]}else{[Abstract]})
    body
    let kw=if other{p("keywords_other")}else{meta.keywords_list.join(if a{"، "}else{", "})}
    if has(kw){block([#strong(if a{[الكلمات المفتاحية:]}else{[Keywords:]}) #kw])}
  }
  let primary-abstract=(s("abstract"),s(if ar{"abstract-ar"}else{"abstract-en"})).filter(has).join(parbreak())
  if has(primary-abstract){pagebreak(weak:true);abs(primary-abstract,ar)}
  pagebreak(weak:true)
  set page(numbering:"1",number-align:center+bottom,footer:context align(center,text(font:latin-serif,size:11pt,counter(page).display("1"))))
  counter(page).update(1)
  counter(heading).update(0)
  show ref:it=>{
    if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  }
  pagebreak(weak:true)
  {
  set heading(numbering:if p("heading_numbers",default:"numbered")=="numbered"{"1.1"}else{none})
  show heading.where(level:1,outlined:true):h=>context{
    pagebreak(weak:true)
    block(width:100%,sticky:true,above:0pt,below:12pt,align(if ar{right}else{left},[#if h.numbering!=none{counter(heading).display(h.numbering);[. ]}#h.body]))
  }
  s("body")
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    front(tr("References","المراجع"),{
      let manual=slots.at("bib_manual",default:none)
      if manual!=none{
        manual
 parbreak()}
    {
        oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:lead,entry-spacing:lead,hanging-indent:.5in)
      }
    })
  }
  [#metadata(none) <najah-appendix>]
  if has(s("appendix")){
    front(tr("Appendices","ملاحق الدراسة"),{
      [#metadata(none) <najah-app-heads>]
      counter(heading).update(0)
      let af(..ns)=if ar{ns.pos().map(ab).join(".")}else{numbering("A.1",..ns.pos())}
      set heading(numbering:af,supplement:tr([Appendix],[ملحق]))
      s("appendix")
    })
  }
  [#metadata(none) <najah-end-appendix>]
  let otherabs=s(if ar{"abstract-en"}else{"abstract-ar"})
  if has(otherabs){
    pagebreak(weak:true)
    set page(margin:margin(not ar),numbering:none,footer:align(center,text(font:latin-serif,size:11pt,if ar{"b"}else{"ب"})))
    abs(otherabs,not ar,other:true)
  }
  if has(p("title_other")) or has(otherabs){
    pagebreak(weak:true)
    set page(margin:margin(not ar),numbering:none,footer:none)
    cover(not ar,other:true)
  }
}
