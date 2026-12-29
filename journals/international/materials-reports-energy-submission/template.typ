#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("data-availability","competing-interests","ai-declaration") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  let title = meta.title
  set document(title: title, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let author-notes=a.filter(x=>has(x.at("note",default:"")))
  let marks(x)=units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(",")
  let sec(k, label) = {
    if has(s(k)) {
      heading(numbering:none,outlined:false,level:1,label)
      s(k)
    }
  }
  let contact()=if not meta.is_blind{
    let val=g("correspondence")
    if has(val){block(width:100%,val)}
    if has(s("contact-details")){s("contact-details");parbreak()}
    for x in a{
      let address=x.at("address",default:"")
      if has(address) and not units(x).any(u=>address in (u.name,u.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
      if has(x.at("email",default:"")) or x.at("corresponding",default:false){
        block(width:100%,[#if x.at("corresponding",default:false){[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if has(x.at("orcid",default:"")){block(width:100%,text(size:11pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in author-notes{footnote(x.note)}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    contact()
  }
  let refs(manual:"bib_manual", automatic:true) = {
    if (automatic and has(s("bibliography"))) or has(s(manual)) {
      heading(numbering:none,outlined:false)[References]
      if automatic and has(s("bibliography")) {render-bib(s("bibliography"),size:11pt,leading:4pt,entry-spacing:4pt)}
      else if has(s(manual)) {s(manual)}
    }
  }
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,hyphenate:false,lang:"en")
  set par(first-line-indent:0pt,leading:6pt,spacing:8pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:11pt,style:"italic")
  show heading.where(level:3):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(size:10pt,weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:(_,y)=>if y==0{(top:.7pt,bottom:.5pt)},inset:(x:4pt,y:4pt))
  show table:set text(size:10pt)
  show table:set par(leading:3pt,spacing:3pt,first-line-indent:0pt,justify:false)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show:oni-figures
  let mode=g("document_part",d:"main")
  let supplemental = has(s("supplementary")) or has(s("supplementary-references"))
  let graphic()={
    show figure: f=>f.body
    s("graphical-abstract")
  }
  let supplement()={
    heading(numbering:none)[Supplementary material]
    if has(meta.title){strong(meta.title);parbreak()}
    if a.len()>0{a.map(x=>x.name).join(", ");parbreak()}
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    counter(heading).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    set heading(numbering:"S1.1")
    if supplemental {
      s("supplementary")
      refs(manual:"supplementary-references",automatic:false)
    }else if mode=="supplement" {
      s("body")
      s("tables")
      s("figures")
      sec("figure-legends",[Figure captions])
      refs()
    }
  }
  let render-appendix() = {
      if has(s("appendix")) {
        let ap=s("appendix")
        let pieces=if ap.has("children"){ap.children}else{(ap,)}
        let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
        for i in range(calc.max(1,starts.len())) {
          let letter=numbering("A",i+1)
          let start=if i==0{0}else{starts.at(i)}
          let stop=starts.at(i+1,default:pieces.len())
          counter(heading).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(figure.where(kind:image)).update(0)
          counter(math.equation).update(0)
          {
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  if mode=="graphical-abstract"{
    set page(width:13cm,height:auto,margin:0pt,numbering:none,header:none,footer:none)
    set par(leading:0pt,spacing:0pt)
    if has(s("graphical-abstract")){graphic()}
  }else if mode=="supplement"{supplement()}
  else{
    author-front()
    sec("abstract",[Abstract])
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[*Keywords:* #meta.keywords_list.join("; ")])}
    s("body")
    s("tables")
    s("figures")
    sec("figure-legends",[Figure captions])
    render-appendix()
    if not meta.is_blind{sec("author-contributions",[CRediT authorship contribution statement])}
    sec("competing-interests",[Declaration of competing interest])
    sec("data-availability",[Data availability])
    sec("ai-declaration",[Declaration of generative AI and AI-assisted technologies])
    if not meta.is_blind and (has(s("acknowledgements")) or has(s("funding"))){
      heading(numbering:none)[Acknowledgements]
      if has(s("acknowledgements")){s("acknowledgements")}
      if has(s("funding")){parbreak();s("funding")}
    }
    refs()
    if not meta.is_blind and has(s("author-biographies")){
      heading(numbering:none)[Author biographies]
      {
        show figure: f=>f.body
        s("author-biographies")
      }
    }
    if mode=="complete" {
      if has(s("graphical-abstract")){pagebreak(weak:true);heading(numbering:none)[Graphical abstract];graphic()}
      if supplemental{pagebreak(weak:true);supplement()}
    }else{
      if has(s("graphical-abstract")){block(width:100%,above:6pt,emph([The graphical abstract is supplied separately.]))}
      if supplemental{block(width:100%,above:6pt,emph([Supplementary material is supplied separately.]))}
    }
  }
}
