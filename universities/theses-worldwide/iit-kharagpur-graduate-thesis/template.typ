#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(k, default:none)
  let has(x) = x not in (none,"",[],[ ])
  let named = not meta.is_blind
  let author = if named and meta.authors.len()>0 {meta.authors.first().name} else {""}
  let kind = get("degree",default:"phd")
  let chap-number(..ns) = if ns.pos().len()==1 {[Chapter #ns.pos().first() #linebreak()]}else{numbering("1.1.1.1",..ns.pos())}
  let app-number(..ns) = if ns.pos().len()==1 {[Appendix #numbering("A",ns.pos().first()) #linebreak()]}else{numbering("A.1.1",..ns.pos())}
  let doctoral = kind == "phd"
  let degree = (phd:"Doctor of Philosophy",ms:"Master of Science (by Research)",mtech:"Master of Technology").at(kind)
  let department = get("department",default:if doctoral {""} else {"Department of Electrical Engineering"})
  let interval = if get("spacing",default:"18") == "24" {24pt} else {18pt}
  let duplex = get("printing",default:"single") == "double"
  set document(title:if has(meta.title){meta.title}else{[Thesis]},author:if has(author){(author,)}else{()})
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set page(paper:get("paper",default:"us-letter"),margin:if duplex {(inside:37.5mm,outside:25mm,top:25mm,bottom:25mm)}else{(left:37.5mm,right:25mm,top:25mm,bottom:25mm)},numbering:none,header:none,footer:none,footer-descent:12mm)
  set par(first-line-indent:12pt,leading:interval - 12pt,spacing:interval + 1pt,justify:true)
  let centered(x,size:12pt,bold:true,italic:false) = align(center,text(size:size,weight:if bold {"bold"}else{"regular"},style:if italic {"italic"}else{"normal"},x))
  {
    set par(first-line-indent:0pt,leading:8pt,spacing:4pt,justify:false)
    centered(upper(meta.title),size:16pt)
    v(1fr)
    if has(author){line(length:100%,stroke:.7pt);align(right,text(size:if doctoral {12pt}else{14pt},weight:"bold",style:"italic",author))}
    v(13mm)
  }
  pagebreak()
  metadata("kgp-title-page")
  {
    set par(first-line-indent:0pt,leading:6pt,spacing:8pt,justify:false)
    centered(upper(meta.title),size:16pt)
    v(19mm)
    centered(if doctoral {[Thesis submitted to the #linebreak() Indian Institute of Technology Kharagpur #linebreak() For award of the degree]}else{[Report submitted to the #linebreak() Indian Institute of Technology, Kharagpur #linebreak() for the award of the degree]},italic:true)
    centered([of],italic:true)
    centered(degree,size:14pt)
    if not doctoral and has(get("specialization")){centered([in #get("specialization")])}
    centered([by],italic:true)
    if has(author){centered(author,size:14pt)}
    if named and has(get("roll_no")){centered([Roll No.: #get("roll_no")])}
    if named and has(get("supervisor")){centered([Under the supervision of],bold:false,italic:true);centered(get("supervisor"))}
    if named and get("emblem",default:"yes") == "yes" and has(slot("emblem")){show figure:f=>f.body;align(center,block(width:35mm,slot("emblem")))}
    v(3mm)
    if has(department){centered(upper(department),size:14pt)}
    centered([INDIAN INSTITUTE OF TECHNOLOGY KHARAGPUR],size:14pt)
    if has(get("month_year")){centered(upper(get("month_year")),size:14pt)}
    if named and has(author){centered([© #get("year") #author. All rights reserved.],size:12pt,bold:false)}
  }
  pagebreak()
  counter(page).update(2)
  let intentional-blank() = query(metadata.where(value:"kharagpur-duplex-blank")).any(m=>m.location().page()==here().page()) and not query(heading.where(level:1)).any(h=>h.location().page()==here().page())
  set page(numbering:"i",footer:context{if not intentional-blank(){align(center,counter(page).display("i"))}})
  set heading(numbering:none)
  show heading:set text(size:14pt,weight:"bold",top-edge:12pt)
  show heading:set par(first-line-indent:0pt,leading:interval - 12pt,spacing:interval - 12pt,justify:false)
  show heading:set block(above:interval - 12pt,below:interval - 12pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set heading(hanging-indent:0pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:12pt)
  let front(title,body,outlined:true,start:true,single:true) = {
    if start {pagebreak(weak:true)}
    heading(numbering:none,outlined:outlined,title)
    if single {set par(first-line-indent:0pt,leading:2pt,spacing:8pt,justify:true);body} else {body}
  }
  let signature(label) = {
    block(width:100%,{[Signature: #line(length:40mm,stroke:.5pt)];parbreak();[Name: #line(length:40mm,stroke:.5pt)];parbreak();text(size:11pt,label)})
  }
  if named and doctoral {
    front([CERTIFICATE OF APPROVAL],{
      if has(slot("approval")){slot("approval")}
      else {
        align(right,get("signed_date"))
        [Certified that the thesis entitled #strong(meta.title), submitted by #author for the degree of Doctor of Philosophy, has been accepted by the examination board following the viva-voce examination.]
        v(18mm)
        grid(columns:(1fr,1fr,1fr),column-gutter:10mm,row-gutter:18mm,align:left+top,signature([Member of the DSC]),signature([Member of the DSC]),signature([Member of the DSC]),signature([Supervisor]),[],signature([Supervisor]),signature([External Examiner]),[],signature([Chairman]))
      }
    },start:false)
  }
  if named {
    front([CERTIFICATE],{
      if has(slot("certificate")){slot("certificate")}
      else {[This is to certify that the work entitled #emph(meta.title), submitted by #author to the Indian Institute of Technology, Kharagpur, is a record of bona fide research under my/our supervision, worthy of consideration for the degree of #degree.]}
      v(25mm)
      grid(columns:(1fr,1fr),column-gutter:15mm,align:left+top,[#line(length:60mm,stroke:.5pt) #linebreak() Supervisor(s)], [#line(length:60mm,stroke:.5pt) #linebreak() Supervisor(s)])
      if has(get("supervisor")){parbreak();get("supervisor")}
      parbreak()
      [Date: #get("signed_date")]
    },start:doctoral)
    front([DECLARATION],{
      if has(slot("declaration")){slot("declaration")}
      else {
        [I certify that:]
        enum(numbering:"a.", [The work is original and was carried out by me under my supervisor(s).], [It has not been submitted elsewhere for another degree or diploma.], [I have followed the Institute’s thesis preparation guidelines.], [I have complied with the Institute’s ethical code.], [All material from other sources has been properly credited, cited and used with necessary permission.], [Quoted text from other sources is properly identified and referenced.])
      }
      v(20mm)
      align(right, [#line(length:55mm,stroke:.5pt) #linebreak() Signature of the Student #linebreak() #author])
      [Date: #get("signed_date")];parbreak();[Place: #get("place")]
    })
    if doctoral and has(slot("biography")){front([BIO-DATA],slot("biography"))}
    if has(slot("dedication")){pagebreak(weak:true);v(1fr);align(center,emph(slot("dedication")));v(1fr)}
    if has(slot("acknowledgements")){front([Acknowledgements],{slot("acknowledgements");v(8mm);align(right,author)})}
  }
  if has(slot("body")) {
    front([CONTENTS],{
      set par(first-line-indent:0pt,leading:3pt,spacing:4pt,justify:false)
      context {
        let title-anchor = query(metadata.where(value:"kgp-title-page")).first()
        link(title-anchor.location(),block(width:100%,[Title Page #box(width:1fr,repeat[.]) i]))
      }
      show outline.entry.where(level:1): e=>{
        let h=e.element
        if h.func()==heading and h.numbering in (chap-number,app-number) {
          let n=counter(heading).at(h.location()).first()
          let label=if h.numbering==chap-number {[Chapter #n]}else{[Appendix #numbering("A",n)]}
          link(h.location(),block(width:100%,[#label #h.body #box(width:1fr,repeat[.]) #e.page()]))
        }else{e}
      }
      outline(title:none,target:heading.where(outlined:true),depth:4,indent:1.5em)
    },outlined:true)
  }
  context {
    if query(figure.where(kind:image)).len()>0 {front([List of Figures],{set par(first-line-indent:0pt,leading:3pt,spacing:4pt);outline(title:none,target:figure.where(kind:image))})}
    if query(figure.where(kind:table)).len()>0 {front([List of Tables],{set par(first-line-indent:0pt,leading:3pt,spacing:4pt);outline(title:none,target:figure.where(kind:table))})}
  }
  if has(slot("symbols")) or has(slot("abbreviations")){front([List of Symbols and Abbreviations],{if has(slot("symbols")){slot("symbols")};if has(slot("abbreviations")){parbreak();slot("abbreviations")}})}
  if has(slot("abstract")){front([Abstract],{slot("abstract"); if has(meta.keywords){parbreak();[Keywords: #meta.keywords]}})}
  if has(slot("body")) or has(slot("bibliography")) or has(slot("appendix")) {
    pagebreak(weak:true)
    if duplex {metadata("kharagpur-duplex-blank");pagebreak(weak:true,to:"odd")}
    counter(page).update(1)
  }
  set page(numbering:"1",footer:context{if not intentional-blank(){align(center,counter(page).display("1"))}})
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:7pt)
  show figure:set block(above:interval,below:interval)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show table:set text(size:11pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)])
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show quote:set par(first-line-indent:0pt,leading:0pt,spacing:4pt)
  let chapter(h) = {
    pagebreak(weak:true)
    if duplex {metadata("kharagpur-duplex-blank");pagebreak(weak:true,to:"odd")}
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    h
  }
  if has(slot("body")) {
    counter(heading).update(0)
    set heading(numbering:chap-number)
    show heading.where(level:1):set align(left)
    show heading.where(level:1):h=>chapter(h)
    slot("body")
  }
  if has(slot("bibliography")){front([References],{render-bib(slot("bibliography"))})}
  if has(slot("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:app-number,supplement:[Appendix])
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    show heading.where(level:1):set align(left)
    show heading.where(level:1):h=>chapter(h)
    slot("appendix")
  }
  if named and has(slot("publications")){front(if doctoral {[Dissemination of Work]}else{[Author's Publications]},slot("publications"))}
  if not doctoral and named and has(slot("biography")){front([BIO-DATA],slot("biography"))}
}
