#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  let val(k,default:"") = meta.at(k,default:default)
  let slot(k) = slots.at(k,default:none)
  let filled(x) = x not in (none,"",[],[ ])
  let named = not meta.is_blind
  let candidate = if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let guide = if named{val("supervisor")}else{""}
  let co = if named{val("co_supervisor")}else{""}
  let campus = val("campus",default:"Coimbatore")
  let fac = val("faculty")
  let dept = val("department")
  let school = val("school")
  let title = meta.title
  let official-front = val("front_style",default:"official")=="official"
  let front-face = if official-front{latin-sans}else{latin-serif}
  let uni = [AMRITA VISHWA VIDYAPEETHAM]
  set document(title:if filled(title){title}else{[Doctoral Thesis]},author:if filled(candidate){(candidate,)}else{()})
  set page(paper:"a4",margin:(left:1.5in,right:1in,top:1in,bottom:1in),numbering:none,header:none,footer:none,footer-descent:20pt)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:true,leading:6pt,spacing:6pt)
  let centerline(body,size:12pt,bold:false) = align(center,text(size:size,weight:if bold{"bold"}else{"regular"},body))
  let mark(width) = {
    if val("emblem",default:"show")=="show" and filled(slot("emblem")){
      show figure:it=>it.body
      align(center,block(width:width,slot("emblem")))
    }
  }
  let advisor(person,role,detail) = {
    align(center,line(length:48mm,stroke:.5pt))
    if filled(person){centerline(person,bold:true)}
    centerline(role)
    if filled(detail){centerline(detail)}
  }
  {
    set page(margin:(left:1in,right:1in,top:18mm,bottom:18mm))
    set text(font:front-face,size:14pt)
    set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:7pt)
    centerline(title,size:18pt,bold:true)
    v(18mm)
    centerline([A Thesis],size:14pt)
    v(8mm)
    centerline([Submitted in partial fulfilment for the Degree of],size:14pt)
    v(8mm)
    centerline([Doctor of Philosophy under the],size:14pt)
    if filled(fac){v(7mm);centerline(fac,size:14pt)}
    v(18mm)
    if filled(candidate){
      centerline([by],size:14pt)
      v(9mm)
      centerline(if official-front{candidate}else{upper(candidate)},size:16pt)
    }
    v(1fr)
    mark(115mm)
    v(18mm)
    if filled(dept){centerline(dept,size:14pt);v(8mm)}
    if official-front and filled(fac){centerline(fac,size:14pt);v(8mm)}
    if not official-front and filled(school){centerline(school,size:14pt);v(8mm)}
    centerline(uni,size:16pt)
    v(8mm)
    centerline([#upper(campus) CAMPUS (INDIA)],size:14pt)
    if filled(val("month_year")){v(12mm);centerline(val("month_year"),size:15pt)}
  }
  let bonafide() = {
    pagebreak(weak:true)
    {
      set page(margin:(left:1in,right:1in,top:18mm,bottom:18mm))
      set text(font:front-face,size:13pt,top-edge:13pt)
      set par(first-line-indent:0pt,justify:true,leading:10pt,spacing:10pt)
      if official-front and filled(dept){centerline(dept,size:14pt)}
      if not official-front and filled(school){centerline(school,size:14pt)}
      v(9mm)
      centerline(uni,size:17pt,bold:true)
      v(8mm)
      centerline([#upper(campus) CAMPUS],size:14pt)
      v(12mm)
      mark(85mm)
      v(14mm)
      centerline([BONAFIDE CERTIFICATE],size:17pt,bold:true)
      v(10mm)
      if filled(slot("certificate")){slot("certificate")}else{
        [This is to certify that #if filled(title){[the thesis entitled #strong(title)]}else{[this thesis]}, submitted by #candidate#if filled(val("roll")){[ (Roll No. #val("roll"))]}, for the award of the Degree of Doctor of Philosophy #if filled(fac){[under the #fac ]}is a bonafide record of work completed under my/our guidance and supervision at #if filled(dept){[#dept, ]}Amrita Vishwa Vidyapeetham, #campus Campus.]
      }
      v(22mm)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
      if filled(co){
        grid(columns:(1fr,1fr),column-gutter:10mm,align:center+top,
          advisor(guide,[Thesis Advisor],[#val("supervisor_designation") #if filled(dept){linebreak();dept} #linebreak() Amrita Vishwa Vidyapeetham, #campus Campus]),
          advisor(co,[Thesis Co-Advisor],val("co_supervisor_details")))
      }else{
        advisor(guide,[Thesis Advisor],[#val("supervisor_designation") #if filled(dept){linebreak();dept} #linebreak() Amrita Vishwa Vidyapeetham, #campus Campus])
      }
    }
  }
  let declaration() = {
    pagebreak(weak:true)
    {
      set page(margin:(left:1in,right:1in,top:18mm,bottom:18mm))
      set text(font:front-face,size:13pt,top-edge:13pt)
      set par(first-line-indent:0pt,justify:true,leading:10pt,spacing:10pt)
      if filled(dept){centerline(dept,size:14pt)}
      if filled(school){centerline(school,size:14pt)}
      v(8mm)
      centerline(uni,size:17pt,bold:true)
      v(8mm)
      centerline([#upper(campus) CAMPUS],size:14pt)
      v(8mm)
      centerline([DECLARATION],size:15pt,bold:true)
      v(8mm)
      if filled(slot("declaration")){slot("declaration")}else{
        [I, #candidate#if filled(val("roll")){[ (Roll No. #val("roll"))]}, hereby declare that #if filled(title){[the thesis entitled #strong(title)]}else{[this thesis]} records my original work #if filled(guide){[carried out under the guidance of #guide ]}at Amrita Vishwa Vidyapeetham, #campus Campus. To the best of my knowledge this work has not been the basis for the award of any degree, diploma, associateship, fellowship or similar award to any candidate in any University.]
      }
      v(17mm)
      grid(columns:(1fr,1fr),column-gutter:10mm,align:left+top,
        [#strong[Place:] #campus #linebreak() #if filled(val("date")){[#strong[Date:] #val("date")]}],
        align(right,[#line(length:50mm,stroke:.5pt) #linebreak() #strong[Signature of the Scholar]]))
      v(17mm)
      centerline([COUNTERSIGNED],size:14pt)
      set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
      if filled(co){
        grid(columns:(1fr,1fr),column-gutter:10mm,align:center+top,
          advisor(guide,[Thesis Advisor],dept),
          advisor(co,[Thesis Co-Advisor],val("co_supervisor_details")))
      }else{
        advisor(guide,[Thesis Advisor],[#if filled(dept){dept;linebreak()} #if filled(school){school;linebreak()} Amrita Vishwa Vidyapeetham, India])
      }
    }
  }
  if named and filled(candidate){
    if official-front{bonafide();declaration()}else{declaration();bonafide()}
  }
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold",top-edge:12pt)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
  let front(label,body,outlined:false) = {
    pagebreak(weak:true)
    v(26mm)
    {
      show heading.where(level:1):set text(size:25pt,weight:"bold",top-edge:25pt)
      heading(numbering:none,outlined:outlined,label)
    }
    v(14mm)
    body
  }
  let folio(n)=context align(center,move(dx:-.25in,counter(page).display(n)))
  let have = filled(slot("body")) or filled(slot("abstract")) or filled(slot("bibliography")) or filled(slot("appendix"))
  if have{
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"i",footer:folio("i"))
    context{
      if query(heading.where(outlined:true)).len()>0{
        front([Contents],{
          show outline.entry.where(level:1):set text(weight:"bold")
          show outline.entry.where(level:1):set outline.entry(fill:none)
          show outline.entry.where(level:1):set block(above:17.6pt)
          outline(title:none,target:heading.where(outlined:true),depth:4,indent:1.5em)
        })
      }
    }
    if named and filled(slot("acknowledgements")){front([Acknowledgements],slot("acknowledgements"),outlined:true)}
    context{
      if query(figure.where(kind:image)).len()>0{
        front([List of Figures],outline(title:none,target:figure.where(kind:image)),outlined:true)
      }
      if query(figure.where(kind:table)).len()>0{
        front([List of Tables],outline(title:none,target:figure.where(kind:table)),outlined:true)
      }
    }
    if filled(slot("abbreviations")) or filled(slot("symbols")){
      front([Abbreviations],{
        if filled(slot("abbreviations")){slot("abbreviations")}
        if filled(slot("symbols")){parbreak();slot("symbols")}
      },outlined:true)
    }
    if filled(slot("abstract")){
      front([Abstract],{
        slot("abstract")
        if filled(meta.keywords){parbreak();[#strong[Keywords:] #meta.keywords]}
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
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show table:set text(size:11pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
  show heading.where(level:2):set text(size:17pt,top-edge:12pt)
  show heading.where(level:3):set text(size:14pt,top-edge:12pt)
  let chapter(it,appendix:false) = {
    pagebreak(weak:true)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set align(left)
    v(26mm)
    set text(size:25pt,weight:"bold",top-edge:25pt)
    block(above:0pt,below:0pt,[#if appendix{[Appendix]}else{[Chapter]} #counter(heading).display(if appendix{"A"}else{"1"})])
    v(11.3mm)
    block(above:0pt,below:6pt,sticky:true,it.body)
    v(14mm)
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
    set heading(numbering:"A.1.1",supplement:[Appendix])
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    show heading.where(level:1):it=>chapter(it,appendix:true)
    slot("appendix")
  }
  if filled(slot("bibliography")){
    front([References],{
      set text(size:11pt,top-edge:11pt)
      set par(first-line-indent:0pt,leading:5.8pt,spacing:5.8pt)
      render-bib(slot("bibliography"),hanging-indent:28pt)
    },outlined:true)
  }
  if named and filled(slot("publications")){front([List of Publications],slot("publications"),outlined:true)}
}
