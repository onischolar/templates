#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let slots={
    let out=slots
    for (k,safe) in (("data-availability","data-availability-blind"),) {
      let v=slots.at(safe,default:none)
      if meta.is_blind {out.insert(k,v)}
      else if slots.at(k,default:none) in (none,[],[ ]) and v not in (none,[],[ ]) {out.insert(k,v)}
    }
    out
  }
  show: oni-academic-defaults
  let s(k) = slots.at(k,default:[])
  let g(k,d:"") = meta.at(k,default:d)
  let has(x) = x not in (none,"",[],[ ])
  let authors = if meta.is_blind {()} else {meta.authors}
  let affiliations(a) = a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup()
  let units = authors.map(affiliations).flatten().dedup()
  let marks(a) = affiliations(a).map(u=>str(units.position(x=>x==u)+1)).join(",")
  let contacts = authors.filter(a=>a.at("corresponding",default:false))
  set document(title:meta.title,author:authors.map(a=>a.name))
  let sec(k,title) = {
    if has(s(k)) {
      heading(level:1, numbering:none, outlined:false,title)
      s(k)
    }
  }
  let bib(size:10pt,lead:3pt) = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading(level:1,numbering:none,outlined:false)[References]
      if has(s("bibliography")) {
        render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:1.5em)
      } else { s("bib_manual") }
    }
  }

  let part=g("document_part",d:"preview")
  let single=part in ("supplement","popular-summary") or g("column_layout",d:"reprint")=="preprint"
  set page(paper:"us-letter",margin:if single{(left:72pt,right:74pt,top:72pt,bottom:57pt)}else{(x:54pt,top:54pt,bottom:54pt)},columns:if single{1}else{2},numbering:"1",number-align:top+right)
  set columns(gutter:14pt)

  set text(font:latin-serif,size:if single{12pt}else{10pt},lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:true)
  set par(first-line-indent:(amount:15pt,all:true),leading:if single{11.3pt}else{2pt},spacing:if single{11.3pt}else{2pt},justify:true)
  set heading(numbering:(..n)=>numbering(("I.","A.","1.","a.").at(calc.min(n.pos().len(),4)-1),n.pos().last()))
  show heading:set text(weight:"bold",size:if single{12pt}else{10pt})
  show heading:set block(above:12pt,below:5pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[FIG.])
  show figure.where(kind:table):set figure(supplement:[TABLE])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:if single{11pt}else{9pt})
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(inset:(x:3pt,y:4pt))
  show table:set text(size:if single{11pt}else{9pt})
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)

  show figure.where(kind:table):set figure(numbering:"I")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  let front=block(width:100%,{
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    if has(meta.title){block(width:100%,above:0pt,below:9pt,align(center,text(size:if single{16pt}else{14pt},weight:"bold",meta.title)))}

  if authors.len()>0 {
    block(width:100%,above:5pt,below:4pt,align(center,text(size:if single{12pt}else{10pt},authors.map(a=>[#a.name#if marks(a)!=""{super(marks(a))}#if a in contacts{super("*")}]).join(", "))))
    for (i,u) in units.enumerate(){
      block(width:100%,below:3pt,align(center,text(size:if single{11pt}else{9pt},[#super(str(i+1)) #u])))
    }
    for a in contacts {
      let email=a.at("email",default:"")
      if email!=""{block(width:100%,below:3pt,align(center,text(size:if single{11pt}else{9pt},[#text("*") Corresponding author: #a.name, #link("mailto:"+email,email)])))}
    }
  }

    if not meta.is_blind and has(g("collaboration")){block(width:100%,below:4pt,align(center,g("collaboration")))}
    if has(g("date")){block(width:100%,below:5pt,align(center,[(Dated: #g("date"))]))}
    if has(s("abstract")) {
      show footnote: f => [(#f.body)]
      pad(x:if single{25pt}else{30pt},block(above:8pt,below:4pt,s("abstract")))
    }
    if meta.keywords_list.len()>0{pad(x:if single{25pt}else{30pt},block(text(size:9pt,[Keywords: #meta.keywords_list.join(", ")])))}
  })
  if part == "popular-summary" {
    if has(meta.title) {block(width:100%, below:10pt, align(center, strong(meta.title)))}
    sec("popular-summary",[Popular summary])
  } else if part == "supplement" {
    if has(meta.title) {
      block(width:100%, below:10pt, align(center, strong([Supplemental Material: #meta.title])))
    }
    if authors.len()>0 {
      block(width:100%, below:10pt, align(center, authors.map(a=>a.name).join(", ")))
    }
    s("supplementary-material")
  } else {
    if single {front} else {if has(meta.title) or authors.len()>0 or has(s("abstract")){place(top,scope:"parent",float:true,clearance:8pt,front)}}
    slots.body
  if not meta.is_blind {sec("acknowledgements",[ACKNOWLEDGMENTS]);sec("funding",[FUNDING]);sec("author-contributions",[AUTHOR CONTRIBUTIONS]);sec("competing-interests",[COMPETING INTERESTS])}
  sec("data-availability",[DATA AVAILABILITY])
  sec("ai-disclosure",[AI DISCLOSURE])
  if has(s("appendix")){
    counter(heading).update(0)
    let ap=s("appendix")
    let pieces=if ap.has("children"){ap.children}else{(ap,)}
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1 {[Appendix #numbering("A",n.first()):]}
      else {numbering("A.1",..n)}
    },supplement:[Appendix])
    show heading.where(level:1): h=>{
      counter(math.equation).update(0)
      upper(h)
    }
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    if starts.len()==0{heading(level:1,numbering:none)[APPENDIX]}
    ap
  }
  bib(size:if single{11pt}else{9pt},lead:if single{5pt}else{2pt})
    if part=="preview" {sec("supplementary-material",[SUPPLEMENTAL MATERIAL]); sec("popular-summary",[POPULAR SUMMARY])}
    if part == "main" and has(s("popular-summary")) {
      block(width:100%, above:6pt, text(style:"italic", [Popular summary is a separate submission item. Select Document output → Popular summary to export it.]))
    }
    if part == "main" and has(s("supplementary-material")) {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Supplemental Material: Not included in this submission — export Document output → Supplemental material.]))
    }
  }
}
