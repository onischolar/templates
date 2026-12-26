#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(k,default:[])
  let g(k,d:"") = meta.at(k,default:d)
  let has(x) = x not in (none,"",[],[ ])
  let authors = if meta.is_blind {()} else {meta.authors}
  let affiliations(a) = a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup()
  let units = authors.map(affiliations).flatten().dedup()
  let marks(a) = affiliations(a).map(u=>str(units.position(x=>x==u)+1)).join(",")
  let contacts = authors.filter(a=>a.at("corresponding",default:false))
  set document(title:if has(meta.title){meta.title}else{"Untitled manuscript"},author:authors.map(a=>a.name))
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
    }
  }

  let mode=g("paper_mode",d:"ras")
  set page(paper:"us-letter",margin:(x:54pt,top:54pt,bottom:54pt),columns:2,header:none,footer:none,numbering:none)
  set columns(gutter:14.4pt)

  set text(font:latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:true)
  set par(first-line-indent:(amount:10pt,all:true),leading:2pt,spacing:2pt,justify:true)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:10pt)
  show heading:set block(above:12pt,below:5pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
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
  show heading.where(level:1):it=>align(center,smallcaps(it))
  show heading.where(level:1):set text(weight:"regular",size:10pt)
  show heading.where(level:2):set text(style:"italic",weight:"regular")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading:set block(above:12pt,below:7pt)
  show figure.where(kind:table):set figure(supplement:[TABLE],numbering:"I")
  show figure.where(kind:table):set figure.caption(position:top,separator:linebreak())
  show figure.caption.where(kind:table):set align(center)
  show footnote.entry:set text(size:8pt)
  let front=block(width:100%,{
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
    v(16pt)
    if has(meta.title){block(width:100%,below:12pt,align(center,text(size:16pt,weight:"bold",meta.title)))}
    if authors.len()>0 {
      block(width:100%,below:12pt,align(center,text(size:11pt,authors.map(a=>[#a.name#if marks(a)!=""{super(marks(a))}]).join(", ",last:" and "))))
    }
  })
  if has(meta.title) or authors.len()>0{place(top,scope:"parent",float:true,clearance:16pt,front)}
  if not meta.is_blind and (units.len()>0 or authors.any(a=>has(a.at("email",default:""))) or has(s("funding"))) {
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
  if has(s("abstract")){block(above:3pt,below:5pt,text(size:9pt,weight:"bold",[#emph[Abstract]—#s("abstract")]))}
  if meta.keywords_list.len()>0{block(below:7pt,text(size:9pt,weight:"bold",[#emph[Index Terms]—#meta.keywords_list.join(", ")]))}
  oni-run-in-headings(slots.body,levels:(3,4))
  if has(s("appendix")){heading(numbering:none)[Appendix];s("appendix")}
  if not meta.is_blind{sec("acknowledgements",[Acknowledgements]);sec("author-contributions",[Author Contributions]);sec("competing-interests",[Competing Interests])}
  sec("data-availability",[Data Availability])
  bib(size:8pt,lead:2pt)
}
