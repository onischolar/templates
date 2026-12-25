#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  let val(k,default:"") = meta.at(k,default:default)
  let slot(k) = slots.at(k,default:none)
  let filled(x) = x not in (none,"",[],[ ])
  let named = not meta.is_blind
  let candidate = if named and meta.authors.len()>0 {meta.authors.first().name}else{""}
  let guide = if named {val("supervisor")}else{""}
  let joint = if named {val("co_supervisor")}else{""}
  let math-profile = val("profile",default:"general")=="mathematics"
  let dept = if filled(val("department")){val("department")}else if math-profile{[Department of Mathematics]}else{""}
  let subject = if filled(val("subject")){val("subject")}else if math-profile{[Mathematics]}else{""}
  let title = meta.title
  let hi = str(meta.at("lang",default:"en")).split("-").first()=="hi"
  let tr(en,hin) = if hi{hin}else{en}
  let university = tr([University of Delhi],[दिल्ली विश्वविद्यालय])
  let degree = tr([Doctor of Philosophy],[विद्या-वाचस्पति])
  let duplex = val("printing",default:"duplex")=="duplex"
  set document(title:if filled(title){title}else{[Doctoral Thesis]},author:if filled(candidate){(candidate,)}else{()})
  set page(paper:"a4",margin:if duplex{(inside:1.25in,outside:1in,top:1in,bottom:1in)}else{(left:1.25in,right:1in,top:1in,bottom:1in)},numbering:none,header:none,footer:none,footer-descent:20pt)
  set text(font:latin-serif,size:12pt,lang:if hi{"hi"}else{"en"},top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:true,leading:6pt,spacing:6pt)
  let centerline(body,size:12pt,bold:false) = align(center,text(size:size,weight:if bold{"bold"}else{"regular"},body))
  let emblem(width:31mm) = {
    if val("emblem",default:"show")=="show" and filled(slot("emblem")){
      show figure:it=>it.body
      align(center,block(width:width,slot("emblem")))
    }
  }
  {
    set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:7pt)
    v(12mm)
    centerline(title,size:20pt,bold:true)
    v(14mm)
    centerline(tr([Thesis Submitted for the Award],[उपाधि हेतु प्रस्तुत शोधप्रबंध]),size:14pt)
    if not hi{centerline([of the Degree of],size:14pt)}
    centerline(degree,size:17pt,bold:true)
    if filled(subject){centerline(tr([in],[विषय]));centerline(subject,size:16pt)}
    v(12mm)
    if filled(candidate){centerline(tr([By],[प्रस्तुतकर्ता]));v(4mm);centerline(candidate,size:16pt,bold:true)}
    v(1fr)
    emblem(width:33mm)
    v(8mm)
    if filled(dept){centerline(dept,size:14pt,bold:true)}
    if filled(val("faculty")){centerline(val("faculty"))}
    centerline(university,size:16pt,bold:true)
    centerline(tr([Delhi-110007],[दिल्ली-110007]))
    centerline(tr([India],[भारत]))
    v(9mm)
    if filled(val("month_year")){centerline(val("month_year"),size:14pt)}
  }
  let form-head(label,num:none,with-dept:false) = {
    set text(lang:"en")
    if num!=none{align(right,text(size:11pt,[Form No. #num]))}
    grid(columns:(35mm,1fr),column-gutter:5mm,align:right+top,
      emblem(width:32mm),
      align(right,[
        #if with-dept and filled(dept){strong(dept);linebreak()}
        #strong[University of Delhi] #linebreak()
        Delhi-110007, India
      ]))
    v(10mm)
    centerline(label,size:16pt,bold:true)
    v(8mm)
  }
  let sign(person,label) = {
    align(right,line(length:60mm,stroke:.5pt))
    if filled(person){align(right,strong(person))}
    align(right,label)
  }
  if named and filled(candidate){
    pagebreak(weak:true)
    {
      set text(lang:"en")
      form-head([Certificate of Declaration],with-dept:true)
      if filled(slot("declaration")){slot("declaration")}else{
        [I declare that the research presented in #if filled(title){[#strong(title)]}else{[this thesis]} is original and has not been submitted for the award of any other degree or diploma. All material obtained from other sources is acknowledged.]
      }
      v(25mm)
      sign(candidate,[Research Scholar])
      v(17mm)
      sign(guide,[Research Supervisor])
      if filled(joint){v(14mm);sign(joint,[Co-supervisor])}
      v(15mm)
      sign(val("head"),[Head of the Department])
      if filled(val("date")){v(6mm);align(right,[Date: #val("date")])}
    }
    pagebreak(weak:true)
    {
      set text(lang:"en")
      form-head([Certificate of Originality],num:8,with-dept:true)
      if filled(slot("originality")){slot("originality")}else{
        [The research work embodied in #if filled(title){[the thesis entitled #strong(title)]}else{[this thesis]} was carried out by me at #if filled(dept){[#dept, ]} the University of Delhi, Delhi, India. #if filled(val("screening_software")){[The manuscript has been subjected to plagiarism checking using #val("screening_software"). ]}The work submitted for consideration of award of Ph.D. is original.]
      }
      v(30mm)
      sign(candidate,[Name and Signature of the Candidate])
      if filled(val("date")){v(12mm);align(right,[Date: #val("date")])}
    }
    if duplex{pagebreak(to:"odd")}else{pagebreak(weak:true)}
    {
      set text(lang:"en",size:12pt,top-edge:12pt)
      set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
      form-head([Student Approval Form],num:9)
      table(columns:(31%,69%),stroke:.5pt,inset:(x:5pt,top:6pt,bottom:8pt),align:left+top,
        [Name of the Research Scholar],candidate,
        [Department],dept,
        [Degree],[Doctor of Philosophy],
        [University],[University of Delhi],
        [Guide],[#guide #if filled(joint){linebreak();joint}],
        [Thesis Title],title,
        [Thesis Submission Year],val("year"))
      v(7mm)
      centerline([Agreement],size:14pt)
      set par(justify:true)
      [1. I certify that, where applicable, written permission has been obtained from the owners of third-party copyrighted material included in the thesis for the intended distribution.]
      parbreak()
      [2. I grant the University and its agents a non-exclusive licence to archive and provide access to the thesis under the conditions specified on the following page. I retain the remaining ownership rights and may use all or part of this work in future publications.]
      align(right,strong[P.T.O.])
    }
    pagebreak(weak:true)
    {
      set text(lang:"en",size:12pt)
      set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
      align(right,[Page 2 — print on the reverse])
      v(7mm)
      [Conditions:]
      v(3mm)
      let release=val("release",default:"unselected")
      table(columns:(63%,37%),stroke:.5pt,inset:(x:7pt,top:8pt,bottom:10pt),align:left+top,
        [1. Release the entire work for access worldwide immediately. #parbreak() #align(center,strong[OR]) #parbreak() 2. Release the entire work for access worldwide after one year.],
        align(center+horizon,if release=="immediate"{[1. Yes #linebreak() 2. No]}else if release=="embargo"{[1. No #linebreak() 2. Yes]}else{[Not yet selected]}),
        [3. Release the bibliographic details, table of contents and synopsis/summary immediately after award of the Ph.D. degree.],
        align(center+horizon,[Yes]))
      v(5mm)
      if release=="unselected"{
        strong[Choose your access condition before signing this form.]
        parbreak()
      }
      [A blank access choice on the official signed form denotes consent to immediate full access.]
      v(20mm)
      align(left,strong[Signature of the Scholar])
      v(7mm)
      if filled(val("place")){[Place: #val("place")];parbreak()}
      if filled(val("date")){[Date: #val("date")]}
      v(32mm)
      sign(guide,[Signature and seal of the Guide])
    }
  }
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold",top-edge:12pt)
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading.where(level:1):set align(center)
  let front(label,body,outlined:false) = {
    pagebreak(weak:true)
    heading(numbering:none,outlined:outlined,label)
    body
  }
  let folio(n)=context align(center,counter(page).display(n))
  let have = filled(slot("abstract")) or filled(slot("body")) or filled(slot("bibliography")) or filled(slot("appendix"))
  if have{
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"i",footer:folio("i"))
    if named and filled(slot("acknowledgements")){front(tr([Acknowledgement],[आभार]),slot("acknowledgements"),outlined:true)}
    if filled(slot("preface")){front(tr([Preface],[भूमिका]),slot("preface"),outlined:true)}
    if filled(slot("abstract")){
      front(tr([Abstract],[सारांश]),{
        slot("abstract")
        if filled(meta.keywords) and not math-profile{parbreak();[#strong(tr([Keywords:],[बीज शब्द:])) #meta.keywords]}
      },outlined:true)
    }
    if hi and filled(slot("abstract_en")){
      {
        set text(lang:"en")
        front([Abstract],slot("abstract_en"),outlined:true)
      }
    }
    context {
      if query(heading.where(outlined:true)).len()>0{
        front(tr([Table of Contents],[अनुक्रमणिका]),outline(title:none,target:heading.where(outlined:true),depth:4,indent:1.5em))
      }
      if query(figure.where(kind:table)).len()>0{
        front(tr([List of Tables],[सारणियों की सूची]),outline(title:none,target:figure.where(kind:table)),outlined:true)
      }
      if query(figure.where(kind:image)).len()>0{
        front(tr([List of Figures],[चित्रों की सूची]),outline(title:none,target:figure.where(kind:image)),outlined:true)
      }
    }
    if filled(slot("symbols")) or filled(slot("abbreviations")){
      front(tr([Notations and Abbreviations],[संकेत एवं संक्षेपाक्षर]),{
        if filled(slot("symbols")){slot("symbols")}
        if filled(slot("abbreviations")){parbreak();slot("abbreviations")}
      },outlined:true)
    }
  }
  if have{
    pagebreak(weak:true)
    counter(page).update(1)
  }
  set page(numbering:if have{"1"}else{none},footer:if have{folio("1")}else{none})
  set par(first-line-indent:18pt,justify:true,leading:6pt,spacing:6pt)
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:10pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show table:set text(size:11pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
  let chapter(it) = {
    pagebreak(weak:true)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    it
  }
  if filled(slot("body")){
    counter(heading).update(0)
    set heading(numbering:"1.1.1.1")
    show heading.where(level:1):it=>chapter(it)
    slot("body")
  }
  if filled(slot("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1.1",supplement:tr([Appendix],[परिशिष्ट]))
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    show heading.where(level:1):it=>chapter(it)
    slot("appendix")
  }
  if math-profile and named and filled(slot("publications")){
    front([List of Publications],slot("publications"),outlined:true)
  }
  if filled(slot("bibliography")){
    front(tr([References],[संदर्भ ग्रंथ सूची]),{
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
      render-bib(slot("bibliography"),hanging-indent:.5in)
    },outlined:true)
  }
  if not math-profile and named and filled(slot("publications")){
    front(tr([List of Publications],[प्रकाशन सूची]),slot("publications"),outlined:true)
  }
  if math-profile and (filled(val("msc")) or filled(meta.keywords)){
    front([AMS MSC 2020 Classification and Keywords],{
      if filled(val("msc")){[#strong[MSC 2020:] #val("msc")]}
      if filled(meta.keywords){parbreak();[#strong[Keywords:] #meta.keywords]}
    },outlined:true)
  }
}
