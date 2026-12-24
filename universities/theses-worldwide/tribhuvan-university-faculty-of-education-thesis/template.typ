#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let p(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let ne=meta.lang_code=="ne"
  let med=p("degree",default:"med")=="med"
  let phd=p("degree")=="phd"
  let named=not meta.is_blind
  let author=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let tr(en,np)=if ne{np}else{en}
  let school=tr("Tribhuvan University","त्रिभुवन विश्वविद्यालय")
  let faculty=tr("Faculty of Education","शिक्षाशास्त्र सङ्काय")
  let gse=tr("Graduate School of Education","शिक्षाशास्त्र उच्च अध्ययन संस्थान")
  let place=p("place",default:tr("Kathmandu","काठमाडौं"))
  let year=p("year")
  let pubdate=if med{year}else{(p("month"),year).filter(has).join(", ")}
  let size=if ne{16pt}else{12pt}
  let lead=if med{size*.5}else{size}
  let baseline=size+lead
  let nums="०१२३४५६७८९".clusters()
  let localnum(n)=if ne{str(n).clusters().map(c=>nums.at(int(c))).join()}else{str(n)}
  let letters="कखगघङचछजझञटठडढणतथदधनपफबभमयरलवशषसह".clusters()
  let roman(n)=if ne{letters.at(calc.rem(n - 1,letters.len()))}else{numbering("i",n)}
  set document(title:meta.title,author:if has(author){(author,)}else{()})
  set text(font:latin-serif,lang:if ne{"ne"}else{"en"},size:size,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(left:1.5in,right:1in,top:1in,bottom:1in),numbering:none)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  let cl(c,bold:false)=block(width:100%,align(center,text(weight:if bold{"bold"}else{"regular"},c)))
  let degree=if med{tr("Master of Education","शिक्षाशास्त्र स्नातकोत्तर")}else if phd{tr("Doctor of Philosophy in Education","शिक्षाशास्त्रमा विद्यावारिधि")}else{tr("Master of Philosophy in Education","शिक्षाशास्त्रमा दर्शनाचार्य")}
  let cover(inner:false)={
    v(65pt)
    cl(meta.title,bold:not med)
    v(70pt)
    if med{
      cl(tr([A thesis submitted to the Department of #p("department") in partial fulfillment for the Master of Education in #p("program")],[शिक्षाशास्त्र स्नातकोत्तर उपाधिको आंशिक परिपूर्तिका लागि #p("department") मा प्रस्तुत शोधपत्र]))
      v(50pt)
      cl(tr("Submitted by","प्रस्तुतकर्ता"))
      cl(author)
      if inner and named{
        if has(p("registration")){cl([#tr("TU Registration No.:","त्रि.वि. दर्ता नं.:") #p("registration")])}
        if has(p("exam_symbol")){cl([#tr("Exam Symbol No. / Year:","परीक्षा सङ्केत नं. / वर्ष:") #p("exam_symbol")])}
      }
      if has(p("campus")){cl(p("campus"))}
      if has(place){cl(place)}
    }else{
      cl(author)
      v(35pt)
      cl(tr([A #if phd{[Dissertation]}else{[Thesis]} for the Degree of #degree],[#degree उपाधिका लागि प्रस्तुत शोधप्रबन्ध]))
      cl(tr("Submitted to","प्रस्तुत गरिएको"))
      cl(gse)
    }
    cl(faculty)
    cl(school)
    if not med{cl(place)}
    v(1fr)
    cl(pubdate)
    if inner and named{
      if not med and has(p("registration")){cl([#tr("TU Registration No.:","त्रि.वि. दर्ता नं.:") #p("registration")])}
      if med and (has(p("submitted_date")) or has(p("viva_date"))){
        grid(columns:(1fr,1fr),align:left+top,[#tr("Submitted Date:","बुझाएको मिति:") #p("submitted_date")],[#tr("Thesis Viva Date:","मौखिक परीक्षा मिति:") #p("viva_date")])
      }
    }
  }
  cover()
  pagebreak()
  cover(inner:true)
  pagebreak()
  set page(numbering:(..ns)=>roman(ns.pos().first()),number-align:right+top)
  counter(page).update(1)
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
  set heading(numbering:none,supplement:tr([Section],[खण्ड]))
  let display-headings=if med or ne{heading.where(level:1).or(heading.where(level:2))}else{heading.where(level:1).or(heading.where(level:2),heading.where(level:3))}
  show display-headings:set text(size:size,weight:"bold")
  show display-headings:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show display-headings:set block(sticky:true,above:lead,below:lead)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:if med or ne{"normal"}else{"italic"})
  let front(title,content)={
    pagebreak(weak:true)
    heading(numbering:none,outlined:false,title)
    content
  }
  let abs()={
    if has(s("abstract")){
      front(tr("Abstract","शोधसार"),{
        set par(first-line-indent:if med{(amount:.5in,all:false)}else{0pt})
        s("abstract")
        if meta.keywords_list.len()>0{
          parbreak()
          [#emph(tr("Keywords:","मुख्य शब्द:")) #meta.keywords_list.join(", ")]
        }
      })
    }
  }
  if not med{abs()}
  if named{
    pagebreak(weak:true)
    v(if med{2fr}else{150pt})
    cl([© #year #author])
    cl(tr("All Rights Reserved","सर्वाधिकार सुरक्षित"))
    if med{v(1fr)}
    pagebreak(weak:true)
    front(tr("Declaration","स्वमूल्यघोषण"),{
      if has(s("declaration")){s("declaration")}else{
        tr([I declare that this thesis is my own work and that all sources used have been acknowledged.],[यो शोधकार्य मेरो मौलिक कार्य हो र प्रयोग गरिएका सबै स्रोतको उचित उल्लेख गरिएको छ।])
      }
      v(35pt)
      align(right,[#line(length:45mm,stroke:.5pt) #linebreak() #author #linebreak() #p("submitted_date")])
    })
    front(tr("Letter of Recommendation","सिफारिस पत्र"),{
      cl(school)
      cl(faculty)
      cl(if med{p("campus")}else{gse})
      if has(s("recommendation")){s("recommendation")}else{tr([This page is reserved for the supervisor's formal recommendation for examination.],[यो पृष्ठ निर्देशकको औपचारिक सिफारिसका लागि हो।])}
      v(35pt)
      align(right,[#line(length:45mm,stroke:.5pt) #linebreak() #p("supervisor") #linebreak() #tr("Supervisor","शोध निर्देशक")])
    })
    front(tr(if med{"Letter of Approval"}else{"Approval Page"},"स्वीकृति पत्र"),{
      if has(s("approval")){s("approval")}else{tr([This page records the approval of the thesis examination committee.],[यस पृष्ठमा शोध परीक्षा समितिको स्वीकृति अभिलेख गरिन्छ।])}
      let roles=if med{((p("head"),tr("Head of Department","विभागीय प्रमुख")),(p("supervisor"),tr("Supervisor","शोध निर्देशक")),(p("external"),tr("External Examiner","बाह्य परीक्षक")))}else{((p("supervisor"),tr("Supervisor","शोध निर्देशक")),(p("external"),tr("External Examiner","बाह्य परीक्षक")),(p("director"),tr("Director, Graduate School of Education","निर्देशक")),(p("dean"),tr("Dean / Chair","डीन / अध्यक्ष")))}
      for (who,role) in roles{
        v(22pt)
        block(width:100%,align(right,[#line(length:45mm,stroke:.5pt) #linebreak() #who #linebreak() #role]))
      }
      if has(p("viva_date")){p("viva_date")}
    })
  }
  if named and has(s("acknowledgements")){front(tr("Acknowledgements","कृतज्ञता ज्ञापन"),s("acknowledgements"))}
  if med{abs()}
  let abbrev()={if has(s("abbreviations")){front(tr("Abbreviations","सङ्क्षिप्त शब्दसूची"),s("abbreviations"))}}
  if med{abbrev()}
  let tbl=tr([Table],[तालिका])
  let fig=tr([Figure],[चित्र])
  let app=tr([Appendix],[परिशिष्ट])
  let fnum(n)=localnum(n)
  show figure.where(kind:image):set figure(supplement:fig,numbering:fnum)
  show figure.where(kind:table):set figure(supplement:tbl,numbering:fnum)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.35em))
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):it=>{
    let label=[#it.supplement #it.counter.display(it.numbering)]
    if med{block([#label #linebreak() #emph(it.body)])}else{block([#strong(label) #emph(it.body)])}
  }
  show figure.caption.where(position:bottom):it=>{
    let label=[#it.supplement #it.counter.display(it.numbering)]
    if med{block([#emph(label) #linebreak() #it.body])}else{block([#strong(label) #it.body])}
  }
  show table:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show footnote.entry:set text(size:size)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set math.equation(numbering:n=>[(#localnum(n))],supplement:tr([Equation],[समीकरण]))
  context{
    if query(heading.where(outlined:true)).len()>0{
      front(tr("Table of Contents","विषय सूची"),{
        set par(first-line-indent:0pt,leading:lead,spacing:lead)
        outline(title:none,depth:3,indent:1em)
      })
    }
    let main=selector(figure.where(kind:table)).before(<tu-appendix-start>)
    if query(main).len()>0{front(tr("List of Tables","तालिका सूची"),outline(title:none,target:main))}
    let imgs=selector(figure.where(kind:image)).before(<tu-appendix-start>)
    if query(imgs).len()>0{front(tr("List of Figures","चित्र सूची"),outline(title:none,target:imgs))}
  }
  if not med{abbrev()}
  pagebreak(weak:true)
  set page(numbering:(..ns)=>localnum(ns.pos().first()),number-align:right+top)
  counter(page).update(1)
  pagebreak(weak:true)
  counter(heading).update(0)
  {
  show heading.where(level:1,outlined:true):set heading(numbering:if ne{n=>localnum(n)}else{"1"},supplement:tr([Chapter],[अध्याय]))
  show heading.where(level:1,outlined:true):it=>context{
    pagebreak(weak:true)
    let chap=tr("Chapter","अध्याय")
    let n=counter(heading).get().first()
    let words=("एक","दुई","तीन","चार","पाँच","छ","सात","आठ","नौ","दस")
    let nn=if ne and n<=words.len(){words.at(n - 1)}else{localnum(n)}
    block(width:100%,align(center,[#chap #nn#if ne{[ : ]}else{[. ]}#it.body]))
  }
  show ref:it=>{
    if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
  }
  if med or ne{
    show heading.where(level:3):it=>[#strong(it.body)#if ne{[:]}else{[.]}#h(.25em)]
    show heading.where(level:4):it=>[#strong(emph(it.body))#if ne{[:]}else{[.]}#h(.25em)]
    show heading.where(level:5):it=>[#emph(it.body)#if ne{[:]}else{[.]}#h(.25em)]
    oni-run-in-headings(s("body"),levels:(3,4,5))
  }else{
    show heading.where(level:4):it=>[#strong(it.body).#h(.25em)]
    show heading.where(level:5):it=>[#strong(emph(it.body)).#h(.25em)]
    oni-run-in-headings(s("body"))
  }
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    {
      show heading:set text(weight:if med{"regular"}else{"bold"})
      heading(outlined:true,numbering:none,tr("References","सन्दर्भ सूची"))
    }
    let manual=slots.at("bib_manual",default:none)
    if manual!=none{manual; parbreak()}
    {oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:lead,entry-spacing:lead,hanging-indent:.5in)}
  }
  [#metadata(none) <tu-appendix-start>]
  if has(s("appendix")){
    pagebreak(weak:true)
    let ap=s("appendix")
    let ch=if ap.has("children"){ap.children}else{(ap,)}
    let count=ch.filter(c=>c.func()==heading and c.fields().at("depth",default:c.fields().at("level",default:1))==1).len()
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    let apnum(..ns)=if ne{roman(ns.pos().first())}else{numbering("A",..ns.pos())}
    let an(n)=apnum(calc.max(counter(heading).get().first(),1))+localnum(n)
    show figure.where(kind:image):set figure(numbering:an)
    show figure.where(kind:table):set figure(numbering:an)
    set heading(numbering:apnum,supplement:app,outlined:true)
    show heading.where(level:1):it=>{
      pagebreak(weak:true)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      block(width:100%,align(center,[#app #if count>1{counter(heading).display(apnum)} #linebreak() #it.body]))
    }
    if count==0{heading(level:1,outlined:false,[])}
    ap
  }
}
