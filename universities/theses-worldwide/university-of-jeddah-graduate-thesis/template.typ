#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib,oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let ar=m("language")!="english"
  let phd=m("degree")=="doctor"
  let named=not meta.is_blind
  let person=if named{meta.authors.map(a=>a.name).first(default:"")}else{""}
  let private(k)=if named{m(k)}else{""}
  let ar-name=if ar{person}else{private("author_translation")}
  let en-name=if ar{private("author_translation")}else{person}
  let ar-title=if ar{m("title")}else{m("title_ar")}
  let en-title=if ar{m("title_en")}else{m("title")}
  let ar-degree=if phd{[الدكتوراه]}else{[الماجستير]}
  let en-degree=if phd{[Doctor of Philosophy]}else{[Master of Science]}
  let ar-font=("Sakkal Majalla",)+latin-serif
  let face=if ar{ar-font}else{latin-serif}
  let size=if ar{16pt}else{14pt}
  let lead=size/2
  let sheet=(paper:"a4",margin:(top:25mm,bottom:25mm,left:if ar{25mm}else{40mm},right:if ar{40mm}else{25mm}))
  let opposite=(paper:"a4",margin:(top:25mm,bottom:25mm,left:if ar{40mm}else{25mm},right:if ar{25mm}else{40mm}))
  let abjad(n)={
    let letters=("أ","ب","ج","د","هـ","و","ز","ح","ط","ي","ك","ل","م","ن","س","ع","ف","ص","ق","ر","ش","ت","ث","خ","ذ","ض","ظ","غ")
    let i=calc.max(n - 1,0)
    letters.at(calc.rem(i,letters.len()))*(calc.floor(i/letters.len())+1)
  }
  let ar-block(c)={
    set text(font:ar-font,lang:"ar",dir:rtl,region:"SA")
    c
  }
  let en-block(c)={set text(font:latin-serif,lang:"en",dir:ltr);c}
  let active(c,rtl:ar)=if rtl{ar-block(c)}else{en-block(c)}
  let central(c,z:18pt,bold:true)=block(width:100%,{
    set text(size:z,weight:if bold{"bold"}else{"regular"})
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:0pt)
    align(center,c)
  })
  let title=if ar{ar-title}else{en-title}
  let degree=if ar{ar-degree}else{en-degree}
  let school=if ar{[جامعة جدة]}else{[University of Jeddah]}
  let school-en=[University of Jeddah]
  let names=if ar{ar-name}else{en-name}
  let labels=if ar{
    (by:[إعداد],super:[إشراف],approval:[اعتماد الرسالة],committee:[لجنة المناقشة والحكم على الرسالة],ack:[شكر وتقدير],ded:[الإهداء],toc:[قائمة المحتويات],tab:[قائمة الجداول],fig:[قائمة الأشكال],symbols:[قائمة الرموز والمصطلحات],bib:[قائمة المراجع],app:[ملحق],cv:[السيرة الذاتية])
  }else{
    (by:[Prepared by],super:[Supervised by],approval:[Examination Committee Approval],committee:[EXAMINATION COMMITTEE],ack:[Acknowledgements],ded:[Dedication],toc:[TABLE OF CONTENTS],tab:[LIST OF TABLES],fig:[LIST OF FIGURES],symbols:[LIST OF SYMBOLS AND TERMINOLOGY],bib:[LIST OF REFERENCES],app:[Appendix],cv:[Curriculum Vitae])
  }
  set document(title:title,author:if person==""{()}else{(person,)})
  set text(font:face,lang:if ar{"ar"}else{"en"},dir:if ar{rtl}else{ltr},size:size,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:1em,all:true),leading:lead,spacing:lead,justify:true)
  let degree-line()=if ar{
    central([بحث مقدم لنيل درجة #degree في تخصص #m("program")],z:18pt)
  }else{
    central([A thesis submitted for the requirements of the degree of #degree #m("program")],z:16pt)
  }
  let date()=central([#m("defense_hijri") #if has(m("defense_date")){[ – #m("defense_date")]}],z:16pt)
  page(..sheet,numbering:none,header:none,footer:none,{
    v(5mm)
    central(title,z:if ar{24pt}else{20pt})
    v(1fr)
    central(labels.by,z:18pt)
    central(names,z:18pt)
    v(1fr)
    degree-line()
    v(1fr)
    central(labels.super,z:18pt)
    central(private("supervisor"),z:18pt)
    if has(private("supervisor_rank")){central(private("supervisor_rank"),z:16pt)}
    v(1fr)
    central(school,z:14pt)
    central(if ar{[جدة – المملكة العربية السعودية]}else{[Jeddah, Saudi Arabia]},z:14pt,bold:false)
    date()
  })
  page(..sheet,numbering:none,header:none,footer:none,{
    v(1fr)
    ar-block(central([بسم الله الرحمن الرحيم],z:36pt))
    v(1fr)
  })
  if has(s("verse")){
    page(..sheet,numbering:none,header:none,footer:none,{
      ar-block(central([بسم الله الرحمن الرحيم],z:16pt))
      v(1fr)
      ar-block(s("verse"))
      v(1fr)
    })
  }
  page(..sheet,numbering:none,header:none,footer:none,{
    let institution=ar-block({
      set text(size:14pt)
      set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:0pt)
      [المملكة العربية السعودية]
      parbreak()
      [وزارة التعليم]
      parbreak()
      [جامعة جدة]
      if has(m("college")){parbreak();m("college")}
      if has(m("department")){parbreak();m("department")}
    })
    let mark=if has(s("emblem")){{
      show figure:f=>f.body
      block(width:32mm,s("emblem"))
    }}else{box(width:32mm,height:22mm)}
    set text(dir:rtl)
    grid(columns:(1fr,32mm),align:(right+top,left+top),column-gutter:6pt,institution,mark)
    v(1fr)
    active(central(title,z:if ar{24pt}else{20pt}))
    v(1fr)
    active(central(labels.by,z:20pt))
    active(central(names,z:18pt))
    v(1fr)
    active(degree-line())
    v(1fr)
    active(central(labels.super,z:20pt))
    active(central(private("supervisor"),z:18pt))
    active(central(private("supervisor_rank"),z:18pt))
    v(1fr)
    active(date())
  })
  let front-number(n)=if ar{abjad(n)}else{numbering("I",n)}
  set page(..sheet,header:none,footer:context align(center,text(size:12pt,front-number(counter(page).get().first()))),footer-descent:8mm)
  counter(page).update(2)
  let front-title(t,outlined:true)={
    show heading:it=>block(width:100%,sticky:true,above:0pt,below:18pt,central(it.body,z:20pt))
    heading(t,numbering:none,outlined:outlined)
  }
  front-title(labels.approval)
  v(17mm)
  central(title,z:24pt)
  v(15mm)
  central(labels.by,z:16pt)
  central(names,z:16pt)
  v(12mm)
  central(if ar{[تمت الموافقة على قبول هذه الرسالة استكمالاً لمتطلبات درجة #degree في #m("program")]}else{[This thesis has been approved and accepted in partial fulfillment of the requirements for the degree of #degree in #m("program").]},z:16pt)
  v(10mm)
  central(labels.committee,z:16pt)
  v(5pt)
  {
    set text(size:if ar{12pt}else{10pt})
    let members=if named{m("committee").split("\n")}else{()}
    let roles=if ar{([عضو داخلي],[عضو خارجي],[مشرف مشارك],[مشرف رئيس])}else{([Internal],[External],[Co-Advisor],[Advisor])}
    let titles=if ar{([], [الاسم],[المرتبة العلمية],[التخصص],[التوقيع])}else{([], [Name],[Rank],[Field],[Signature])}
    table(columns:(1.2fr,1.6fr,1fr,1fr,1.2fr),stroke:.5pt,inset:(x:3pt,y:7pt),align:start+top,
      table.header(..titles),
      ..range(4).map(i=>(
        roles.at(i),
        [#members.at(i,default:"")],
        [],[],[],
      )).flatten())
  }
  v(1fr)
  central(school,z:16pt)
  date()
  pagebreak(weak:true)
  let front(t,c)={
    front-title(t)
    c
    pagebreak(weak:true)
  }
  if named and has(s("dedication")){
    front(labels.ded,{v(1fr);align(center,s("dedication"));v(1fr)})
  }
  if named and has(s("acknowledgements")){
    front(labels.ack,{v(30pt);set text(size:if ar{14pt}else{12pt});s("acknowledgements")})
  }
  let merge-primary(k) = {
    let a = s("abstract")
    let b = s(k)
    if b in (none, [], [ ]) or b == a { a }
    else if a in (none, [], [ ]) { b }
    else { a; parbreak(); b }
  }
  let absar=if ar{merge-primary("abstract-ar")}else{s("abstract-ar")}
  let absen=if ar{s("abstract-en")}else{merge-primary("abstract-en")}
  if has(absar){
    ar-block({
      set text(size:14pt)
      set par(first-line-indent:(amount:1em,all:true),leading:3pt,spacing:3pt)
      central(ar-title,z:20pt)
      v(14pt)
      central(ar-name,z:18pt)
      v(14pt)
      front-title([المستخلص])
      absar
      let kw=if ar{meta.keywords_list.join("، ")}else{m("keywords_ar")}
      if has(kw){parbreak();[الكلمات المفتاحية: #kw]}
    })
    pagebreak(weak:true)
  }
  if has(absen){
    en-block({
      set text(size:12pt)
      set par(first-line-indent:(amount:1em,all:true),leading:3pt,spacing:3pt)
      central(en-title,z:16pt)
      v(12pt)
      central(en-name,z:14pt)
      v(12pt)
      front-title([Abstract])
      absen
      let kw=if ar{meta.keywords_en_list}else{meta.keywords_list}
      if kw.len()>0{parbreak();[Keywords: #kw.join(", ")]}
    })
    pagebreak(weak:true)
  }
  let nodes(x)=if x.has("children"){x.children}else{(x,)}
  let chapters=nodes(slots.body).any(x=>x.func()==heading)
  let pagenum(loc)={
    let a=query(<jeddah-body>).first(default:none)
    let b=query(<jeddah-summary>).first(default:none)
    if a!=none and loc.page()>=a.location().page() and (b==none or loc.page() < b.location().page()){"1"}else if b!=none and loc.page()>=b.location().page(){"1"}else{front-number}
  }
  if chapters{
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #text(it.body(),size:if ar{14pt}else{12pt})
      #h(.25em)#box(width:1fr,it.fill)#h(.25em)#context numbering(pagenum(it.element.location()),..counter(page).at(it.element.location()))
    ]))
    front(labels.toc,outline(title:none,depth:3,indent:1em))
    context if query(figure.where(kind:table)).any(x=>x.outlined){front(labels.tab,outline(title:none,target:figure.where(kind:table)))}
    context if query(figure.where(kind:image)).any(x=>x.outlined){front(labels.fig,outline(title:none,target:figure.where(kind:image)))}
  }
  if has(s("symbols")){front(labels.symbols,s("symbols"))}
  set page(..sheet,header:none,footer:context{
    if not query(<jeddah-chapter-open>).any(h=>h.location().page()==here().page()){
      align(center,text(size:12pt,counter(page).display("1")))
    }
  },footer-descent:8mm)
  counter(page).update(1)
  [#metadata(none)<jeddah-body>]
  let chapter-num(n)={
    let words=("الأول","الثاني","الثالث","الرابع","الخامس","السادس","السابع","الثامن","التاسع","العاشر")
    if ar{[الفصل #words.at(n - 1,default:str(n))]}else{[Chapter #numbering("I",n)]}
  }
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{chapter-num(n.first())}else{numbering("1.1",..n)}
  },supplement:if ar{[قسم]}else{[Section]})
  show heading.where(level:1):set heading(supplement:if ar{[الفصل]}else{[Chapter]})
  let ordinary-heading(it)={
    set text(size:(if ar{18pt}else{16pt},if ar{16pt}else{14pt}).at(it.level - 2,default:if ar{16pt}else{14pt}),weight:"bold")
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    block(width:100%,sticky:true,above:2*lead,below:lead,it)
  }
  show heading.where(level:2):ordinary-heading
  show heading.where(level:3):ordinary-heading
  show heading.where(level:4):ordinary-heading
  show heading.where(level:5):ordinary-heading
  show heading.where(level:6):ordinary-heading
  let chapter-render(it)={
    if it.numbering!=none{
      pagebreak(weak:true)
      [#metadata(none)<jeddah-chapter-open>]
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      block(width:100%,sticky:true,{
        context central(counter(heading).display(it.numbering),z:if ar{20pt}else{14pt})
        v(14mm)
        central(it.body,z:if ar{18pt}else{14pt})
        v(14mm)
      })
    }else{
      block(width:100%,sticky:true,above:lead,below:15pt,central(it.body,z:if ar{20pt}else{18pt}))
    }
  }
  set figure(numbering:n=>numbering("1.1",counter(heading).get().first(),n),gap:8pt)
  show figure.where(kind:image):set figure(supplement:if ar{[شكل]}else{[Figure]})
  show figure.where(kind:table):set figure(supplement:if ar{[جدول]}else{[Table]})
  show figure.caption:set text(size:if ar{14pt}else{12pt},weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show table:set text(size:if ar{14pt}else{12pt})
  show table:set par(first-line-indent:0pt,leading:4pt)
  set table(align:start+top,inset:(x:4pt,y:5pt))
  set math.equation(numbering:n=>[(#numbering("1.1",counter(heading).get().first(),n))],supplement:if ar{[معادلة]}else{[Equation]})
  set footnote(numbering:page-footnotes("1"))
  show footnote.entry:set text(size:if ar{14pt}else{12pt})
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  show quote.where(block:true):set par(leading:4pt,spacing:4pt)
  show quote.where(block:true):set block(inset:if ar{(right:20mm)}else{(left:20mm)})
  {
    show heading.where(level:1):chapter-render
    slots.body
  }
  if has(s("bibliography")){
    pagebreak(weak:true)
    {
      show heading.where(level:1):it=>block(width:100%,sticky:true,above:lead,below:15pt,central(it.body,z:if ar{20pt}else{18pt}))
      heading(labels.bib,numbering:none)
    }
    let es=slots.at("bib_entries",default:())
    if es.len()>0 and es.all(e=>e.label==none){
      render-bib(s("bib_manual"),size:if ar{14pt}else{12pt},leading:3pt,entry-spacing:9pt)
      let arabic=es.filter(e=>e.lang=="ar")
      let other=es.filter(e=>e.lang!="ar")
      if arabic.len()>0{ar-block({set text(size:14pt);oni-bib-default(entries:arabic,mode:"hanging",hanging-indent:1cm,leading:4pt,entry-spacing:9pt)})}
      if other.len()>0{en-block({set text(size:12pt);oni-bib-default(entries:other,mode:"hanging",hanging-indent:1cm,leading:3pt,entry-spacing:9pt)})}
    }else{render-bib(s("bibliography"),size:if ar{14pt}else{12pt},leading:4pt,entry-spacing:9pt)}
  }
  if has(s("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{[#labels.app (#n.first())]}else{numbering("1.1",..n)}
    },supplement:labels.app)
    show heading.where(level:1):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      block(width:100%,sticky:true,above:lead,below:lead,central(it,z:if ar{20pt}else{18pt}))
    }
    set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    if not nodes(s("appendix")).any(x=>x.func()==heading and x.depth==1){heading([])}
    s("appendix")
  }
  if named and has(s("cv")){pagebreak(weak:true);heading(labels.cv,numbering:none);s("cv")}
  if has(s("summary")){
    pagebreak(weak:true)
    set page(..opposite,header:none,footer:context align(center,counter(page).display("1")),footer-descent:8mm)
    counter(page).update(1)
    [#metadata(none)<jeddah-summary>]
    active({
      set text(size:if ar{14pt}else{16pt})
      central(if ar{en-title}else{ar-title},z:if ar{14pt}else{20pt})
      v(14pt)
      central(if ar{en-name}else{ar-name},z:if ar{14pt}else{18pt})
      v(14pt)
      central(if ar{[SUMMARY]}else{[ملخص]},z:if ar{16pt}else{20pt})
      v(14pt)
      s("summary")
    },rtl:not ar)
  }
}
