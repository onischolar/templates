#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("data-availability", "anonymous-data-availability"),) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
  } else { slots }
  show: oni-academic-defaults
  let s(k) = slots.at(k,default:[])
  let g(k,d:"") = meta.at(k,default:d)
  let has(x) = x not in (none,"",[],[ ])
  let mode=g("paper_mode",d:"ras")
  let blinded=meta.is_blind
  let authors = if blinded {()} else {meta.authors}
  let affiliations(a) = a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup()
  let units = authors.map(affiliations).flatten().dedup()
  let marks(a) = affiliations(a).map(u=>str(units.position(x=>x==u)+1)).join(",")
  let contacts = authors.filter(a=>a.at("corresponding",default:false))
  set document(title:if has(meta.title){meta.title}else{none},author:authors.map(a=>a.name))
  let sec(k,title) = {
    if has(s(k)) {
      heading(level:1, numbering:none, outlined:false,title)
      s(k)
    }
  }
  let bib(size:10pt,lead:3pt) = {
    if has(s("bibliography")) {
      heading(level:1,numbering:none,outlined:false)[References]
      render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:1.5em)
    } else if has(s("bib_manual")) {
      heading(level:1,numbering:none,outlined:false)[References]
      s("bib_manual")
    }
  }

  let sii=mode=="ras-a4"
  set page(paper:if sii{"a4"}else{"us-letter"},margin:if sii{(left:54.1pt,right:30.45pt,top:103.5pt,bottom:54pt)}else{(x:54pt,top:54pt,bottom:54pt)},columns:2,header:none,footer:none,numbering:none)
  set columns(gutter:if sii{11.9pt}else{14.4pt})

  set text(font:latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:true)
  set par(first-line-indent:(amount:if sii{14.4pt}else{10pt},all:true),leading:if sii{1pt}else{2pt},spacing:if sii{6pt}else{2pt},justify:true)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:10pt)
  show heading.where(depth:2):set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(inset:(x:3pt,y:4pt))
  show table:set text(size:8pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)

  let nums(..args)={
    let n=args.pos()
    if n.len()==1{numbering("I.",n.last())}
    else if n.len()==2{numbering("A.",n.last())}
    else if n.len()==3{numbering("1)",n.last())}
    else{numbering("a)",n.last())}
  }
  set heading(numbering:nums)
  let caps(c)={show regex("[a-z]+"):x=>text(size:.8em,upper(x.text));c}
  show heading.where(level:1):it=>context block(width:100%,sticky:true,above:12pt,below:7pt,align(center,{
    set text(weight:"regular",size:10pt)
    set par(first-line-indent:0pt)
    if it.numbering!=none {numbering(it.numbering,..counter(heading).at(it.location()));h(.3em)}
    caps(it.body)
  }))
  show heading.where(level:1):set text(weight:"regular",size:10pt)
  show heading.where(level:2):set text(style:"italic",weight:"regular")
  show heading.where(depth:3):it=>context text(size:10pt,style:"italic",weight:"regular",[
    #if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()));h(.3em)}#it.body: ] )
  show heading.where(depth:4):it=>context text(size:10pt,style:"italic",weight:"regular",[
    #if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()));h(.3em)}#it.body: ] )
  show heading.where(depth:2):set block(above:12pt,below:7pt,sticky:true)
  show figure.where(kind:table):set figure(supplement:[TABLE],numbering:"I")
  show figure.where(kind:table):set figure.caption(position:top,separator:linebreak())
  show figure.caption.where(position:top):it=>context align(center,block(sticky:true,{
    set par(first-line-indent:0pt,leading:2pt)
    [#it.supplement #it.counter.display(it.numbering)]
    linebreak()
    caps(it.body)
  }))
  show footnote.entry:set text(size:8pt)
  let front=block(width:100%,{
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    v(16pt)
    if has(meta.title){block(width:100%,below:12pt,align(center,text(size:16pt,weight:"bold",hyphenate:not sii,meta.title)))}
    if mode=="ral" {v(23pt)}
    if authors.len()>0 {
      block(width:100%,below:12pt,align(center,text(size:11pt,authors.map(a=>[#a.name#if marks(a)!=""{super(marks(a))}]).join(", ",last:" and "))))
    }
  })
  if has(meta.title) or authors.len()>0{place(top,scope:"parent",float:true,clearance:16pt,front)}
  if not blinded and (units.len()>0 or authors.any(a=>has(a.at("email",default:""))) or has(s("funding"))) {
    footnote(numbering:n=>"",{
      if has(s("funding")){s("funding");parbreak()}
      for (i,u) in units.enumerate() {
        [#super(str(i+1)) #authors.filter(a=>u in affiliations(a)).map(a=>a.name).join(", "), #u#if authors.filter(a=>u in affiliations(a) and has(a.at("email",default:""))).len()>0{[; #authors.filter(a=>u in affiliations(a) and has(a.at("email",default:""))).map(a=>a.email).dedup().join(", ")]}.]
        parbreak()
      }
      for a in authors.filter(a=>affiliations(a).len()==0 and has(a.at("email",default:""))){[#a.name (#a.email).];parbreak()}
    })
    counter(footnote).update(0)
  }
  if has(s("abstract")){
    if sii {block(above:3pt,below:5pt,{
      set par(first-line-indent:(amount:10.1pt,all:true),leading:1.35pt)
      text(size:9pt,weight:"bold",[#emph[Abstract]—#s("abstract")])
    })}else{block(above:3pt,below:5pt,text(size:9pt,weight:"bold",[#emph[Abstract]—#s("abstract")]))}
  }
  if mode!="ral" and meta.keywords_list.len()>0{block(below:7pt,text(size:9pt,weight:"bold",[#emph[Index Terms]—#meta.keywords_list.sorted(key:x=>lower(x)).join(", ")]))}
  oni-run-in-headings(slots.body,levels:(3,4))
  if has(s("appendix")){
    heading(numbering:none)[Appendix]
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    oni-run-in-headings(s("appendix"),levels:(3,4))
  }
  let ai=s("ai-use")
  let ack=if blinded{[]}else{s("acknowledgements")}
  if has(ack) or has(ai) {
    heading(level:1,numbering:none,outlined:false)[Acknowledgment]
    if has(ack){ack}
    if has(ack) and has(ai){parbreak()}
    if has(ai){ai}
  }
  if not blinded{sec("author-contributions",[Author Contributions]);sec("competing-interests",[Competing Interests])}
  sec("data-availability",[Data Availability])
  bib(size:8pt,lead:if sii{1.2pt}else{2pt})
}
