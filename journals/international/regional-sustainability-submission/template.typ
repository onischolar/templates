#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(if meta.is_blind and k in ("data-availability","ai-disclosure"){k+"-blind"}else{k},default:[])
  let has(x)=x not in (none,[],[ ],"")
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let a=if named{meta.authors}else{()}
  let name(u)=if u.at("name_en",default:"")!=""{u.name_en}else{u.at("name",default:"")}
  let units(x)=x.at("affiliation_list",default:()).map(name).filter(v=>v!="").dedup()
  let aff=a.map(units).flatten().dedup()
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:(x:31.75mm,y:25.4mm),numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:10.5pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:3.4pt,spacing:6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:"1.1.")
  show heading:set text(size:10.5pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading:set block(above:11pt,below:5pt,sticky:true)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:8pt) if g("line_numbers",d:true) and mode in ("main","complete")
  show selector(figure).or(raw).or(footnote.entry):set par.line(numbering:none)
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(justify:false,leading:3.4pt,spacing:4pt)
  show figure.caption:set text(size:10.5pt)
  show figure:set block(above:8pt,below:8pt)
  set table(stroke:(x,y)=>if y==0{(top:0.8pt,bottom:0.5pt)}else{none},inset:(x:4pt,y:4pt),align:left+top)
  set math.equation(numbering:"(1)")
  let section(k,h)=if has(s(k)){heading(numbering:none,outlined:false,h);s(k);parbreak()}
  let front(authors:false)={
    block(width:100%,below:8pt,[#strong[Article type] #linebreak() #g("article_type",d:"Full Length Article")])
    if has(meta.title){block(width:100%,below:8pt,text(weight:"bold",meta.title))}
    if authors and a.len()>0{
      block(width:100%,below:6pt,a.map(x=>[#x.name#if units(x).len()>0{super(units(x).map(u=>numbering("a",aff.position(v=>v==u)+1)).join(","))}#if x.at("corresponding",default:false){super("*")}#if has(x.at("note",default:"")){footnote(x.note)}]).join(", "))
      for (i,u) in aff.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #u])}
      for x in a.filter(x=>x.at("corresponding",default:false)){
        if has(x.at("email",default:"")){block(width:100%,[E-mail address: #x.email (#x.name).])}
        if has(x.at("address",default:"")){block(width:100%,x.address)}
      }
    }
  }
  let private-sections()={
    if named{
      section("author-contributions",[Authorship contribution statement])
      section("funding",[Funding])
      section("ethics-statement",[Ethics Statement])
    }
  }
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10.5pt,leading:3.4pt,entry-spacing:4pt)}else{s("bib_manual")}
  }
  let ap()=if has(s("appendix")){
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(supplement:[Appendix],numbering:"A.1.")
    show figure.where(kind:image):set figure(numbering:"S1")
    show figure.where(kind:table):set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    heading(numbering:none)[Appendix]
    s("appendix")
  }
  if mode=="title-page"{front(authors:true);private-sections()}
  else if mode=="competing-interests"{if named{section("competing-interests",[Declaration of competing interest])}}
  else if mode=="supplement"{heading(numbering:none)[Supplementary material];s("supplementary");ap();bib()}
  else{
    front(authors:true)
    section("abstract",[Abstract])
    if meta.keywords_list.len()>0{heading(numbering:none,outlined:false)[Keywords];meta.keywords_list.join("; ");parbreak()}
    s("body")
    section("tables",[Tables])
    section("figures",[Figures])
    section("data-availability",[Data availability])
    section("ai-disclosure",[Declaration of generative AI and AI-assisted technologies in the writing process])
    if named{private-sections();section("acknowledgements",[Acknowledgements])}
    bib()
    ap()
    if mode=="complete" {
      if named{section("competing-interests",[Declaration of competing interest])}
      section("supplementary",[Supplementary material])
    } else {
      if named and has(s("competing-interests")){block(width:100%,[Declaration of competing interest is supplied separately.])}
      if has(s("supplementary")){block(width:100%,[Supplementary material is supplied separately.])}
    }
  }
}
