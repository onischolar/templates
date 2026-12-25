#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  let val(k,default:"") = meta.at(k,default:default)
  let slot(k) = slots.at(k,default:none)
  let filled(x) = x not in (none,"",[],[ ])
  let named = not meta.is_blind
  let candidate = if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let supervised = val("supervision",default:"supervised")=="supervised"
  let guide = if named and supervised{val("supervisor")}else{""}
  let joint = if named and supervised{val("co_supervisor")}else{""}
  let institution = [BIRLA INSTITUTE OF TECHNOLOGY AND SCIENCE, PILANI]
  let duplex = val("printing",default:"single")=="duplex"
  let title = meta.title
  set document(title:if filled(title){title}else{[Doctoral Thesis]},author:if filled(candidate){(candidate,)}else{()})
  set page(paper:"a4",margin:if duplex{(inside:1.25in,outside:1in,top:1in,bottom:1in)}else{(left:1.25in,right:1in,top:1in,bottom:1in)},numbering:none,header:none,footer:none,footer-descent:20pt)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:true,leading:6pt,spacing:6pt)
  let centerline(body,size:12pt,bold:false) = align(center,text(size:size,weight:if bold{"bold"}else{"regular"},body))
  let mark = {
    if val("logo",default:"show")=="show" and filled(slot("emblem")){
      show figure:it=>it.body
      align(center,block(width:39mm,slot("emblem")))
    }
  }
  let cover() = {
    set text(font:latin-sans,size:13pt)
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
    v(8mm)
    centerline(title,size:18pt,bold:true)
    v(18mm)
    centerline([THESIS],size:14pt,bold:true)
    v(8mm)
    centerline([Submitted in partial fulfilment],size:13pt)
    centerline([of the requirements for the degree of],size:13pt)
    centerline([DOCTOR OF PHILOSOPHY],size:14pt,bold:true)
    v(17mm)
    if filled(candidate){
      centerline([by],size:13pt)
      v(6mm)
      centerline(upper(candidate),size:16pt,bold:true)
    }
    if supervised and (filled(guide) or filled(joint)){
      v(18mm)
      centerline([Under the Supervision of],size:13pt)
      if filled(guide){centerline(guide,size:16pt,bold:true)}
      if filled(joint){centerline(joint,size:16pt,bold:true)}
    }
    v(1fr)
    mark
    v(10mm)
    centerline(institution,size:14pt,bold:true)
    if filled(val("year")){centerline(val("year"),size:14pt,bold:true)}
  }
  cover()
  pagebreak(weak:true)
  cover()
  if named and filled(candidate){
    pagebreak(weak:true)
    {
      set text(font:latin-sans,size:12pt)
      set par(first-line-indent:0pt,justify:true,leading:6pt,spacing:6pt)
      centerline(institution,size:14pt,bold:true)
      v(26mm)
      centerline([CERTIFICATE],size:18pt,bold:true)
      v(17mm)
      if filled(slot("certificate")){
        slot("certificate")
      }else if supervised{
        [This is to certify that #if filled(title){[the thesis entitled #strong(title)]}else{[this thesis]}, submitted by #candidate #if filled(val("roll")){[ (ID No. #val("roll"))]} for the award of the Ph.D. degree at the Institute, embodies original work carried out under my/our supervision.]
      }else{
        [This thesis is submitted under Regulation 8.20(a) of the Academic Regulations for Doctoral Programmes, which permits an eligible faculty member or professional to undertake research without the benefit of a supervisor.]
        parbreak()
        [I certify that #if filled(title){[the thesis entitled #strong(title)]}else{[this thesis]}, submitted by #candidate #if filled(val("roll")){[ (ID No. #val("roll"))]} for the award of the Ph.D. degree at the Institute, embodies my original work.]
      }
      let sign(person,role,designation) = {
        v(21mm)
        align(left,line(length:55mm,stroke:.5pt))
        role
        if filled(person){parbreak();upper(person)}
        if filled(designation){parbreak();designation}
      }
      if supervised{
        sign(guide,[Signature of the Supervisor],val("supervisor_designation"))
        if filled(joint){sign(joint,[Signature of the Co-supervisor],val("co_supervisor_designation"))}
      }else{
        sign(candidate,[Signature],val("designation"))
        if filled(val("roll")){parbreak();[ID No. #val("roll")]}
      }
      if filled(val("date")){v(15mm);[Date: #val("date")]}
    }
  }
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold",top-edge:12pt)
  show heading.where(level:1):set text(size:14pt)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
  show heading.where(level:1):set align(center)
  let front(label,body,outlined:false) = {
    pagebreak(weak:true)
    heading(numbering:none,outlined:outlined,label)
    body
  }
  let folio(n)=context align(center,counter(page).display(n))
  let have = filled(slot("body")) or filled(slot("abstract")) or filled(slot("bibliography")) or filled(slot("appendix"))
  if have{
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"i",footer:folio("i"))
    if named and filled(slot("acknowledgements")){front([Acknowledgements],slot("acknowledgements"),outlined:true)}
    if filled(slot("abstract")){
      front([Abstract],{
        slot("abstract")
        if filled(meta.keywords){parbreak();[#strong[Keywords:] #meta.keywords]}
      },outlined:true)
    }
    context {
      if query(heading.where(outlined:true)).len()>0{
        front([Table of Contents],outline(title:none,target:heading.where(outlined:true),depth:4,indent:1.5em))
      }
      if query(figure.where(kind:table)).len()>0{
        front([List of Tables],outline(title:none,target:figure.where(kind:table)),outlined:true)
      }
      if query(figure.where(kind:image)).len()>0{
        front([List of Figures],outline(title:none,target:figure.where(kind:image)),outlined:true)
      }
    }
    if filled(slot("symbols")) or filled(slot("abbreviations")){
      front([List of Abbreviations and Symbols],{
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
  if filled(slot("conclusion")){front([Conclusions],slot("conclusion"),outlined:true)}
  if filled(slot("contributions")){front([Specific Contributions],slot("contributions"),outlined:true)}
  if filled(slot("future_work")){front([Future Scope of Work],slot("future_work"),outlined:true)}
  if filled(slot("bibliography")){
    front([References],{
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
      render-bib(slot("bibliography"),hanging-indent:.5in)
    },outlined:true)
  }
  if filled(slot("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1.1",supplement:[Appendix])
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    show heading.where(level:1):it=>chapter(it)
    slot("appendix")
  }
  if named and (filled(slot("publications")) or filled(slot("presentations"))){
    front([List of Publications and Presentations],{
      if filled(slot("publications")){slot("publications")}
      if filled(slot("presentations")){parbreak();slot("presentations")}
    },outlined:true)
  }
  if named and (filled(slot("profile")) or filled(slot("biography"))){
    front([Brief Biography of the Candidate],{
      if filled(candidate){strong(candidate);parbreak()}
      if filled(slot("profile")){slot("profile")}
      if filled(slot("biography")){parbreak();slot("biography")}
    },outlined:true)
  }
  if named and supervised and filled(slot("supervisor_biography")){
    front([Brief Biography of the Supervisor],{
      if filled(guide){strong(guide);parbreak()}
      slot("supervisor_biography")
    },outlined:true)
  }
}
