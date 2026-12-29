#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k,d:none)=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let two=g("columns",d:"two")=="two"
  let separate=g("title_page",d:false)
  let serif=("Latin Modern Roman",)+latin-serif
  let sans=("Latin Modern Sans",)+latin-sans
  let affiliations(a)=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let affs=authors.map(affiliations).flatten().dedup()
  let author-line(a)={
    let nm=if has(a.at("orcid",default:"")){link("https://orcid.org/"+a.orcid,a.name)}else{a.name}
    let marks=affiliations(a).map(u=>str(affs.position(v=>v==u)+1)).join(",")
    [#nm#if affs.len()>1 and marks!=""{super(marks)}]
  }
  let section(k,t)=if has(s(k)){heading(numbering:none,outlined:false,t);s(k)}
  set document(title:if has(meta.title){meta.title}else{none},author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:(x:if two{20mm}else{30mm},top:if two{20mm}else{30mm},bottom:30mm),columns:if two{2}else{1},
    footer:context{
      set text(font:sans,size:10.91pt)
      set par(first-line-indent:0pt)
      line(length:100%,stroke:.4pt+rgb("#555555"))
      align(center,counter(page).display())
    },footer-descent:20%)
  set columns(gutter:20pt)
  set text(font:serif,size:10.91pt,top-edge:.85em,bottom-edge:-.15em)
  set par(justify:true,leading:2.64pt,spacing:2.64pt,first-line-indent:(amount:10.91pt,all:true))
  set heading(numbering:"1.1")
  show heading:set text(font:sans,size:14.35pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:16pt,below:10pt,sticky:true)
  show heading.where(level:2):set text(size:11.96pt)
  show heading.where(level:2):set block(above:14pt,below:7pt)
  show heading.where(level:3):set text(size:10.91pt)
  show heading.where(level:3):set block(above:14pt,below:7pt)
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:4):set text(font:serif,size:10.91pt,weight:"bold")
  set math.equation(numbering:"(1)")
  set figure(gap:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[: ])
  show figure.caption:set text(font:sans,size:8.97pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show table:set text(size:9pt)
  set table(inset:(x:3pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show footnote.entry:set text(size:8.97pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  let front()={
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
    set text(font:sans)
    if has(meta.title){block(width:100%,below:16pt,text(size:20.66pt,weight:"regular",meta.title))}
    if authors.len()>0{
      block(width:100%,below:14pt,text(size:11.96pt,authors.map(author-line).join([, ],last:[ and ])))
      for (i,u) in affs.enumerate(){
        block(width:100%,text(size:8.97pt,[#if affs.len()>1{super(str(i+1))}#u]))
        v(3pt,weak:true)
      }
    }
  }
  let title-notes()=if named{
    for a in authors{
      let parts=()
      if has(a.at("email",default:"")){parts.push(link("mailto:"+a.email,a.email))}
      if has(a.at("url",default:"")){parts.push(link(a.url))}
      if has(a.at("present_address",default:"")){parts.push([Present address: #a.present_address])}
      if has(a.at("note",default:"")){parts.push(a.note)}
      if parts.len()>0{footnote(numbering:_=>"",[#a.name: #parts.join([; ])])}
    }
    if has(s("author-note")){footnote(numbering:_=>"",s("author-note"))}
    if has(s("contact-details")){footnote(numbering:_=>"",s("contact-details"))}
    counter(footnote).update(0)
  }
  if separate{
    if has(meta.title) or authors.len()>0{
      page(columns:1,footer:none,{
        align(center+horizon,front())
        title-notes()
      })
    }
    if has(s("abstract")) or meta.keywords_list.len()>0{
      page(columns:1,footer:none,{
        align(horizon,{
          heading(numbering:none,outlined:false)[Abstract]
          s("abstract")
          if meta.keywords_list.len()>0{block(width:100%,above:7pt,[#strong[Keywords:] #meta.keywords_list.join(", ")])}
        })
      })
    }
    counter(page).update(1)
  }else{
    if has(meta.title) or authors.len()>0{
      if two{place(top,scope:"parent",float:true,clearance:16pt,block(width:100%,front()))}
      else{front();v(16pt)}
    }
    title-notes()
    if has(s("abstract")){
      if two{block(width:100%,below:3pt,text(weight:"bold",s("abstract")))}
      else{block(width:100%,inset:(x:15pt),above:10pt,below:16pt,s("abstract"))}
    }
    if meta.keywords_list.len()>0{block(width:100%,above:3pt,below:7pt,[#strong[Keywords:] #meta.keywords_list.join(", ")])}
  }
  oni-run-in-headings(s("body"),levels:(4,))
  section("tables",[Tables])
  section("figures",[Figures])
  if named{
    section("acknowledgements",[Acknowledgements])
    section("funding",[Funding])
    if has(s("author-contributions")) or has(s("ai-declaration")){
      heading(numbering:none,outlined:false)[Author contributions]
      s("author-contributions")
      if has(s("ai-declaration")){block(width:100%,above:3pt,[#strong[AI disclosure:] #s("ai-declaration")])}
    }
    section("data-availability",[Data availability])
    section("competing-interests",[Competing interests])
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10.91pt,leading:2.64pt,entry-spacing:2.64pt,hanging-indent:17pt)}
    else{s("bib_manual")}
  }
  if has(s("appendix")){
    counter(heading).update(0)
    {
      set heading(supplement:[Appendix],numbering:"A.1")
      s("appendix")
    }
  }
  section("supplementary",[Supplementary material])
  section("popular-summary",[Popular summary])
}
