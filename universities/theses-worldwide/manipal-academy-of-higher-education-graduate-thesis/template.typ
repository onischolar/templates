#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let val(k,default:"") = meta.at(k,default:default)
  let slot(k) = slots.at(k,default:none)
  let filled(x) = x not in (none,"",[],[ ])
  let named = not meta.is_blind
  let name = if named and meta.authors.len()>0 {meta.authors.first().name}else{""}
  let guide = if named {val("supervisor")}else{""}
  let coguide = if named {val("co_supervisor")}else{""}
  let institute = [Manipal Academy of Higher Education]
  let colour = val("form_colour",default:"colour")=="colour"
  let orange = if colour{rgb("#8b400c")}else{black}
  let paper-colour = if colour{rgb("#faeee5")}else{white}
  set document(title:if filled(meta.title){meta.title}else{[Doctoral Thesis]},author:if filled(name){(name,)}else{()})
  set page(paper:"a4",margin:1in,numbering:none,header:none,footer:none,footer-descent:20pt)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:true,leading:6pt,spacing:6pt)
  let centerline(body,size:12pt,bold:false) = align(center,text(size:size,weight:if bold{"bold"}else{"regular"},body))
  let mark(width:90mm) = {
    if val("institution_mark",default:"show")=="show" and filled(slot("logo")){
      show figure:it=>it.body
      align(center,block(width:width,slot("logo")))
    }else{
      centerline(institute,size:17pt,bold:true)
    }
  }
  let field(label,body) = {
    if filled(body){[#strong(label): #body];parbreak()}
  }
  {
    set page(margin:(left:9mm,right:9mm,top:9mm,bottom:9mm),fill:paper-colour)
    set text(font:latin-sans,tracking:.8pt)
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
    block(width:100%,height:277mm,stroke:2pt+orange,inset:(left:18mm,right:18mm,top:10mm,bottom:10mm),[
      #mark(width:105mm)
      #v(6mm)
      #line(length:100%,stroke:.5pt+gray)
      #v(12mm)
      #centerline(meta.title,size:28pt)
      #v(1fr)
      #line(length:100%,stroke:.5pt+gray)
      #v(5mm)
      #centerline([A THESIS SUBMITTED TO],size:18pt)
      #centerline(upper("Manipal Academy of Higher Education"),size:18pt)
      #v(1fr)
      #centerline([FOR FULFILLMENT OF THE REQUIREMENT FOR THE],size:11pt)
      #centerline([AWARD OF THE DEGREE],size:12pt)
      #centerline([OF],size:9pt)
      #centerline([DOCTOR OF PHILOSOPHY],size:12pt)
      #if filled(name){
        centerline([BY])
        v(4mm)
        centerline(name)
      }
      #if filled(guide) or filled(coguide){
        v(5mm)
        centerline([UNDER THE GUIDANCE OF])
        v(4mm)
        if filled(guide){centerline(guide);if filled(val("supervisor_details")){centerline(val("supervisor_details"),size:11pt)}}
        if filled(coguide){centerline(coguide);if filled(val("co_supervisor_details")){centerline(val("co_supervisor_details"),size:11pt)}}
      }
      #v(1fr)
      #if filled(val("institution")){block(width:100%,fill:white,inset:4mm,centerline(val("institution"),size:11pt))}
      #if filled(val("month_year")){centerline(val("month_year"))}
    ])
  }
  let signature(person,label,details) = {
    v(17mm)
    strong(label)
    v(6mm)
    align(left,line(length:55mm,stroke:.5pt))
    if filled(person){person;parbreak()}
    if filled(details){details;parbreak()}
    if filled(val("month_year")){val("month_year")}
  }
  let cert(person,role,details) = {
    pagebreak(weak:true)
    set page(fill:paper-colour)
    set par(first-line-indent:0pt,justify:true,leading:6pt,spacing:6pt)
    set text(font:latin-sans,size:14pt,top-edge:1em)
    mark(width:105mm)
    v(7mm)
    centerline(text(fill:orange,[CERTIFICATE]),size:18pt,bold:true)
    v(19mm)
    if filled(slot("certificate")) and role==[Research Guide]{
      slot("certificate")
    }else{
      [This is to certify that the work incorporated in this thesis #if filled(meta.title){[#strong(meta.title)]} submitted by #name was carried out under my supervision. No part has previously been submitted for a degree or examination at any university. The sources of references, assistance and material used in the work have been acknowledged.]
    }
    signature(person,role,details)
  }
  if named and filled(name){
    cert(guide,[Research Guide],val("supervisor_details"))
    if filled(coguide){
      cert(coguide,[Research co-guide],val("co_supervisor_details"))
    }
  }
  set heading(numbering:none)
  show heading:set text(font:latin-serif,size:12pt,weight:"bold",top-edge:12pt)
  show heading.where(level:1):set text(size:14pt)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
  show heading.where(level:1):set align(center)
  let front(title,body,outlined:false) = {
    pagebreak(weak:true)
    heading(numbering:none,outlined:outlined,title)
    body
  }
  let folio(n) = context align(center,counter(page).display(n))
  let content = filled(slot("body")) or filled(slot("abstract")) or filled(slot("bibliography"))
  if content{
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"i",footer:folio("i"))
    if filled(slot("abstract")){
      front([Abstract],{
        slot("abstract")
        if filled(meta.keywords){parbreak();[#strong[Keywords:] #meta.keywords]}
      },outlined:true)
    }
  }
  if named and filled(name){
    pagebreak(weak:true)
    {
      set page(fill:paper-colour,margin:1in)
      set text(font:latin-sans,size:11pt,top-edge:1em)
      mark(width:90mm)
      v(5mm)
      centerline(text(fill:orange,[Declaration of originality of research work and thesis by the PhD scholar and supervisor]),size:17pt,bold:true)
      v(8mm)
      if filled(slot("declaration")){slot("declaration")}else{
        [I declare that the research and thesis are my original work. The methods, records and processes have been documented honestly, all significant assistance has been acknowledged and the work has been screened in accordance with the institution's plagiarism policy.]
      }
      v(12mm)
      align(left,line(length:55mm,stroke:.5pt))
      field([Name of the PhD Scholar],name)
      field([Registration Number],val("registration"))
      field([Place],val("place"))
      field([Date],val("date"))
      v(8mm)
      if filled(guide){
        [I, #guide, certify that the work of #name is original and has not been submitted for another degree or diploma of this or any other institution.]
      }else{
        [I certify that the work of #name is original and has not been submitted for another degree or diploma of this or any other institution.]
      }
      v(12mm)
      align(left,line(length:55mm,stroke:.5pt))
      field([Name of the Research Supervisor],guide)
      field([Details],val("supervisor_details"))
      field([Institution],val("institution"))
      field([Place],val("place"))
      field([Date],val("date"))
    }
  }
  if content{
    pagebreak(weak:true)
    set page(numbering:"i",footer:folio("i"))
    if named and filled(slot("acknowledgements")){front([Acknowledgement],slot("acknowledgements"),outlined:true)}
    context {
      if query(heading.where(outlined:true)).len()>0{
        front([Contents],outline(title:none,target:heading.where(outlined:true),depth:4,indent:1.5em))
      }
      if query(figure.where(kind:table)).len()>0{
        front([List of Tables],outline(title:none,target:figure.where(kind:table)),outlined:true)
      }
      if query(figure.where(kind:image)).len()>0{
        front([List of Figures],outline(title:none,target:figure.where(kind:image)),outlined:true)
      }
    }
    if filled(slot("abbreviations")) or filled(slot("symbols")){
      front([Abbreviations],{
        if filled(slot("abbreviations")){slot("abbreviations")}
        if filled(slot("symbols")){parbreak();slot("symbols")}
      },outlined:true)
    }
  }
  if content or filled(slot("appendix")){
    pagebreak(weak:true)
    counter(page).update(1)
  }
  set page(numbering:if content or filled(slot("appendix")){"1"}else{none},footer:if content or filled(slot("appendix")){folio("1")}else{none})
  set par(first-line-indent:18pt,justify:true,leading:6pt,spacing:6pt)
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:10pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set table(inset:(x:5pt,y:4pt),align:left+top)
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
  if filled(slot("conclusion")){
    front([Summary and Conclusion],slot("conclusion"),outlined:true)
  }
  if filled(slot("bibliography")){
    front([Bibliography],{
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
      render-bib(slot("bibliography"),hanging-indent:.5in)
    },outlined:true)
  }
  if named and filled(slot("publications")){
    front([List of Publications],slot("publications"),outlined:true)
  }
  if named and filled(slot("presentations")){
    front([List of Conference Presentations],slot("presentations"),outlined:true)
  }
  if filled(slot("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1.1",supplement:[Annexure])
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    show heading.where(level:1):it=>chapter(it)
    slot("appendix")
  }
  if named and (filled(slot("profile")) or filled(slot("biography")) or ("age","address","email","phone","achievements").any(k=>filled(val(k)))){
    front([Biodata],{
      set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
      field([Name],name)
      field([Age],val("age"))
      field([Permanent address],val("address"))
      field([Email],val("email"))
      field([Contact number],val("phone"))
      field([Achievements],val("achievements"))
      if filled(slot("profile")){slot("profile")}
      if filled(slot("biography")){parbreak();slot("biography")}
    },outlined:true)
  }
}
