#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k) = slots.at(k,default:[])
  let g(k,d:"") = meta.at(k,default:d)
  let has(x) = x not in (none,"",[],[ ])
  let affiliations(a) = a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup()
  let sec(k,title) = {
    if has(s(k)) {
      heading(level:1, numbering:none, outlined:false,title)
      s(k)
    }
  }
  let bib(size:10pt,lead:3pt) = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading(level:1,numbering:none,outlined:false)[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:1.5em)}
      else{s("bib_manual")}
    }
  }

  let format=g("format",d:"proceedings")
  let review=format in ("soda-review","sosa-review")
  let blind=meta.is_blind
  let single=review or format=="soda-final"
  let authors=if blind{()}else{meta.authors}
  let cm=("New Computer Modern",)+latin-serif
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:if review{1in}else{(left:61.25pt,right:60.5pt,top:77pt,bottom:77pt)},columns:if single{1}else{2},
    footer:context{if not review and not blind {
      if has(g("copyright_line")){align(right,text(size:8pt,g("copyright_line")))}
    }})
  set columns(gutter:12pt)

  set text(font:cm,size:if review{11pt}else{10pt},lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:true)
  set par(first-line-indent:(amount:18pt,all:false),leading:4pt,spacing:4pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:if review{11pt}else{10pt})
  show heading:set block(above:12pt,below:5pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[: ])
  show figure.caption:set text(size:if review{11pt}else{9pt})
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(inset:(x:3pt,y:4pt))
  show table:set text(size:if review{11pt}else{9pt})
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  // SIAM's theorem-like environments share one section-local sequence.
  let theorem-group=selector(figure.where(kind:"theorem")).or(figure.where(kind:"lemma"),figure.where(kind:"proposition"),figure.where(kind:"corollary"),figure.where(kind:"definition"),figure.where(kind:"example"),figure.where(kind:"remark"))
  let theorem-number=n=>[#counter(heading).get().first().#counter(theorem-group).get().first()]
  show theorem-group:set figure(numbering:theorem-number)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],number-align:start)
  show heading.where(level:1):item=>{
    if item.numbering!=none {counter(math.equation).update(0);counter(theorem-group).update(0)}
    item
  }
  show footnote.entry:set text(size:if review{11pt}else{8pt})
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)

  show heading:set text(size:if review{12pt}else{10pt})
  show heading:set block(above:12pt,below:5pt,sticky:true)
  // The official double-column proceedings macro centers only title and authors.
  // Affiliation/contact marks use symbolic author notes, independent of body footnotes.
  let key(a)={
    let u=affiliations(a).join("; ")
    if has(u) {u} else if has(a.at("email",default:"")) {a.name} else {""}
  }
  let author-keys=authors.map(key).filter(has).dedup()
  let mark(i)=("*","†","‡","§","¶","‖").at(calc.rem(i,6)) * (calc.floor(i/6)+1)
  let byline=authors.map(a=>[
    #a.name#if has(key(a)) {super(mark(author-keys.position(k=>k==key(a))))}
  ]).join(", ",last:" and ")
  let front = block(width:100%,{
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    if has(meta.title) {
      block(width:100%,above:if review{4pt}else{20pt},below:15pt,align(center,text(size:if review{17pt}else{17.2pt},meta.title)))
    }
    if authors.len()>0 {
      block(width:100%,below:15pt,align(center,text(size:12pt,byline)))
    }
    if format=="alenex-review" and has(g("journal_status")){block(width:100%,above:6pt,g("journal_status"))}
    if review and not blind and authors.len()>0 {
      align(center,authors.map(a=>[ #affiliations(a).join("; ") #if has(a.at("email",default:"")){a.email} ]).join(linebreak()))
    }
    if review and has(s("abstract")) {block(width:100%,above:8pt,below:10pt,[*Abstract.* #s("abstract")])}
  })
  if review {
    front
    if has(meta.title) or has(s("abstract")){pagebreak(weak:true)}
  } else {
    if authors.len()>0 or has(meta.title) {if single{front}else{place(top,scope:"parent",float:true,clearance:8pt,front)}}
    if author-keys.len()>0 {
      place(bottom+left,float:true,block(width:100%,{
        set text(size:8pt)
        set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
        line(length:50%,stroke:.35pt)
        for (i,k) in author-keys.enumerate(){
          let people=authors.filter(a=>key(a)==k)
          let unit=people.map(affiliations).flatten().dedup().join("; ")
          let mails=people.map(a=>a.at("email",default:"")).filter(has)
          block[#super(mark(i)) #if has(unit){unit}#if mails.len()>0{if has(unit){[ (]};mails.map(m=>link("mailto:"+m,m)).join(", ");if has(unit){[)]}}.]
        }
      }))
    }
    sec("abstract",[Abstract.])
  }
  slots.body
  if has(s("appendix")) and format!="alenex-final"{
    counter(heading).update(0)
    set heading(numbering:"A.1", supplement: [Appendix])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)],number-align:start)
    show theorem-group:set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#counter(theorem-group).get().first()])
    s("appendix")
  }
  if format=="alenex-final" and has(s("appendix")) {block(width:100%,above:6pt,text(style:"italic")[Review-only appendix is not included in the ALENEX proceedings. Select ALENEX review to inspect it, or SIAM Proceedings for the complete draft to deposit in a public repository.])}
  if (not blind and has(s("acknowledgements"))) or has(s("anonymous-acknowledgements")) or has(s("ai-use")) {
    heading(numbering:none)[Acknowledgments]
    if not blind and has(s("acknowledgements")){s("acknowledgements");parbreak()}
    if (blind or not has(s("acknowledgements"))) and has(s("anonymous-acknowledgements")){s("anonymous-acknowledgements");parbreak()}
    if has(s("ai-use")){s("ai-use")}
  }
  if not blind {sec("funding",[Funding]);sec("author-contributions",[Author Contributions])}
  sec("data-availability",[Data availability])
  bib(size:if review{11pt}else{8pt},lead:3pt)
}
