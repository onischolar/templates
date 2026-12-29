#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let font=("TeX Gyre Termes",)+latin-serif
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let all-affs=authors.map(units).flatten().dedup()
  let details(a)={
    for (k,label) in (("email","E-mail"),("orcid","ORCID"),("present_address","Present address"),("note","Author note")){
      if has(a.at(k,default:"")){[#label: #a.at(k)];parbreak()}
    }
  }
  let section(k,t)={if has(s(k)){heading(numbering:none,t);s(k)}}
  let refs()={
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none)[References]
      render-bib(s("bibliography"),size:11pt,leading:2.6pt,entry-spacing:5pt,hanging-indent:1em)
    }
  }
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:(x:23.75mm,top:47mm,bottom:30mm),columns:1,
    numbering:none,
    header:context{
      set text(font:font,size:10.91pt)
      set par(leading:3pt,first-line-indent:0pt,justify:false)
      [Enterprise Modelling and Information Systems Architectures]
      line(length:100%,stroke:.5pt)
      let p=counter(page).get().first()
      [#if calc.even(p){strong(str(p));h(.8em)}#if named and calc.even(p){if authors.len()>0{[ #authors.first().name#if authors.len()>1{[ et al.]}]}}else if has(g("short_title")){g("short_title")}#h(1fr)#if calc.odd(p){strong(str(p))}]
    },
    header-ascent:12mm)
  set text(font:font,size:10.91pt,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:2.64pt,spacing:2.64pt,first-line-indent:(amount:4mm,all:false),justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:11.96pt)
  show heading.where(level:2):set text(size:11.96pt)
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt,style:"italic")
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt)
  show figure.caption:set align(center)
  set table(inset:(x:4pt,y:3pt))
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  if mode=="title-page"{
    set page(header:none,margin:1in)
    set par(first-line-indent:0pt,justify:false,spacing:5pt)
    if has(meta.title){block(width:100%,below:12pt,text(size:17.22pt,weight:"bold",meta.title))}
    if has(g("subtitle")){block(width:100%,below:12pt,text(size:14.35pt,weight:"bold",g("subtitle")))}
    for a in authors{
      strong(a.name)
      parbreak()
      if units(a).len()>0{units(a).join("; ");parbreak()}
      details(a)
    }
    if named{section("author-note",[Author note]);section("acknowledgements",[Acknowledgements]);section("funding",[Funding])}
    return
  }
  if mode=="supplement"{
    set page(header:none,margin:1in)
    section("supplementary",[Supplementary Material])
    refs()
    return
  }
  if mode=="cover-letter"{
    set page(header:none,margin:1in)
    set par(first-line-indent:0pt,justify:false,spacing:6pt)
    if has(meta.title){block(width:100%,below:12pt,text(weight:"bold",meta.title))}
    if named and has(s("cover-letter")){s("cover-letter")}
    return
  }
  {
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    if has(meta.title){block(width:100%,below:5.7pt,text(size:17.28pt,weight:"bold",meta.title))}
    if has(g("subtitle")){block(width:100%,inset:(left:15mm),below:14.2pt,text(size:14.35pt,weight:"bold",g("subtitle")))}
    if authors.len()>0{
      block(width:100%,above:8pt,below:5.7pt,text(size:14.35pt,authors.map(a=>[
        #a.name#let u=units(a)
        #if a.at("corresponding",default:false){super("*")}
        #if u.len()>0{super(u.map(v=>numbering("a",all-affs.position(x=>x==v)+1)).join(","))}
      ]).join(", ")))
      set text(size:9pt)
      for (i,u) in all-affs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
    }
  }
  if has(s("abstract")){
    block(width:100%,above:12pt,below:14pt,{
      set par(first-line-indent:0pt,justify:true)
      [Abstract. #emph(s("abstract"))]
    })
  }
  if meta.keywords_list.len()>0{
    block(width:100%,below:8.5pt,[Keywords. #meta.keywords_list.join(" • ")])
  }
  let body={
    if named and (authors.any(a=>has(a.at("email",default:"")) or has(a.at("orcid",default:"")) or has(a.at("present_address",default:"")) or has(a.at("note",default:""))) or has(s("acknowledgements")) or has(s("author-note")) or has(s("funding")) or has(s("contact-details"))){
      footnote(numbering:n=>"",{
        for a in authors{
          if a.at("corresponding",default:false){[#super("*") Corresponding author. #a.name];parbreak()}
          if has(a.at("email",default:"")) or has(a.at("orcid",default:"")) or has(a.at("present_address",default:"")) or has(a.at("note",default:"")){
            [#a.name];parbreak();details(a)
          }
        }
        for k in ("acknowledgements","funding","author-note","contact-details"){if has(s(k)){s(k);parbreak()}}
      })
      counter(footnote).update(n=>calc.max(0,n - 1))
    }
    slots.at("body",default:[])
    if has(s("appendix")){
      counter(heading).update(0)
      {
        set heading(numbering:"A.1",supplement:[Appendix])
        show heading.where(level:1):h=>context block(width:100%,above:10pt,below:6pt,sticky:true,[
          Appendix #numbering("A",counter(heading).at(h.location()).first()) #h.body
        ])
        let a=s("appendix")
        if not (if a.has("children"){a.children}else{(a,)}).any(x=>x.func()==heading and x.depth==1){heading(numbering:none)[Appendix]}
        a
      }
    }
    refs()
    if mode=="complete"{
      section("supplementary",[Supplementary Material])
      if named{section("cover-letter",[Cover Letter])}
    }else{
      if has(s("supplementary")){[(Supplementary material is supplied separately.)]}
      if named and has(s("cover-letter")){[(Cover letter is a separate submission item.)]}
    }
  }
  columns(2,gutter:12.5mm,body)
}
