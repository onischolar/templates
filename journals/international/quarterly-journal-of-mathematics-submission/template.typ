#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let mode=g("document_part",d:"main")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let safe(k)=s(if named{k}else{k+"-blind"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:11pt,lang:"en",top-edge:11pt,bottom-edge:0pt)
  set par(leading:4pt,spacing:4pt,first-line-indent:1em,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold",top-edge:1em,bottom-edge:0pt)
  show heading:set par(first-line-indent:0pt,leading:4pt)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:11pt,style:"italic")
  show heading.where(level:3):set text(size:11pt,style:"italic",weight:"regular")
  show heading.where(level:4).or(heading.where(level:5)):set text(size:10.5pt,style:"italic",weight:"regular")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let pair(l,v)=if has(v){block(width:100%,[#strong(l): #v])}
  let field(l,v)=if has(v){heading(numbering:none,l);v}
  let title()={
    set par(first-line-indent:0pt,justify:false)
    block(width:100%,below:10pt,sticky:true,align(center,text(size:17pt,weight:"bold",top-edge:1em,meta.title)))
    if named and authors.len()>0{
      block(width:100%,align(center,authors.map(a=>{
        let mark=units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(",")
        [#a.name#if has(mark){super(mark)}]
      }).join(", ")))
      for (i,u) in orgs.enumerate(){block([#super(str(i+1)) #u])}
      let ca=authors.filter(a=>a.at("corresponding",default:false))
      if ca.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));ca=e.slice(0,calc.min(1,e.len()))}
      for a in authors{
        if has(a.at("email",default:"")){pair(if a in ca{[Corresponding author]}else{[Email]},[#a.name — #a.email])}
        if has(a.at("address",default:"")) and not units(a).any(u=>u==a.address){pair([Address],[#a.name — #a.address])}
        if has(a.at("orcid",default:"")){pair([ORCID],[#a.name — #a.orcid])}
      }
      s("author-note")
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:4pt,entry-spacing:5pt,hanging-indent:18pt)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context block(width:100%,sticky:true,[Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body])
    let b=s("appendix")
    if not b.at("children",default:(b,)).any(x=>x.func()==heading and x.depth==1){heading[Additional material]}
    b
  }
  if mode=="cover"{title();if named{field([Cover letter],s("cover-letter"))};return}
  if mode=="supplement"{field([Supplementary material],s("supplementary"));refs();return}
  title()
  field([Abstract],s("abstract"))
  if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join(", "))}
  if has(g("msc")){pair([Mathematics Subject Classification],g("msc"))}
  s("body");s("figures");s("tables");appendix()
  if named{
    if has(s("funding")) or has(g("funding_details")){
      heading(numbering:none)[Funding]
      if has(s("funding")){s("funding")}
      if has(g("funding_details")){parbreak();g("funding_details")}
    }
    field([Acknowledgements],s("acknowledgements"))
  }
  field([Data availability],safe("data-availability"))
  field([Conflict of interest],safe("competing-interests"))
  refs()
  field([Figure legends],s("figure-legends"))
  if mode=="complete"{
    if has(s("supplementary")){pagebreak(weak:true);field([Supplementary material],s("supplementary"))}
    if named and has(s("cover-letter")){pagebreak(weak:true);field([Cover letter],s("cover-letter"))}
  }else{
    if has(s("supplementary")){block[Supplementary material is supplied separately.]}
    if named and has(s("cover-letter")){block[Cover letter is supplied separately.]}
  }
}
