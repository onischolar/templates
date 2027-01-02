#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let safe(k)=s(if named{k}else{k+"-blind"})
  let mode=g("document_part",d:"main")
  let art=g("article_type",d:"original")
  let title=if art=="review" and not lower(meta.title).contains("review"){"Review: "+meta.title}
    else if art=="mini-review" and not lower(meta.title).contains("mini-review"){"Mini-review: "+meta.title}
    else{meta.title}
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let size=if g("font_size",d:"12")=="10"{10pt}else{12pt}
  let lead=size*1.3
  set document(title:title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:3cm,y:5cm),numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:size,lang:"en",region:"GB",top-edge:size,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:size,weight:"bold")
  show heading:set block(above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:size)
  show figure.caption:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  // The journal asks for essential note content in the text rather than footnotes.
  show footnote:f=>context{
    pdf.artifact([#metadata(f.location())<wmr-inline-note>])
    [ (#f.body)]
  }
  show footnote.entry:f=>context{if not query(<wmr-inline-note>).any(m=>m.value==f.note.location()){f}}
  set footnote.entry(separator:none)
  let pair(l,v)=if has(v){block(width:100%,[#strong(l): #v])}
  let field(l,v)=if has(v){heading(numbering:none,l);v;parbreak()}
  let front()={
    block(width:100%,above:0pt,below:lead,sticky:true,text(size:16pt,weight:"bold",top-edge:1em,title))
    if named and authors.len()>0{
      block(width:100%,authors.map(a=>{
        let mark=units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(",")
        [#a.name#if has(mark){super(mark)}#if a.at("corresponding",default:false){super("*")}]
      }).join(", "))
      for (i,u) in orgs.enumerate(){block([#super(str(i+1)) #u])}
      let ca=authors.filter(a=>a.at("corresponding",default:false))
      if ca.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));ca=e.slice(0,calc.min(1,e.len()))}
      for a in ca{pair([Corresponding author],a.name);pair([Email],a.at("email",default:""));pair([Address],a.at("address",default:""))}
      pair([Postal address],g("correspondence_address"))
      for a in authors{
        if has(a.at("orcid",default:"")){pair([ORCID],[#a.name — #a.orcid])}
      }
      s("author-note")
    }
  }
  let abstract()={
    field([Abstract],s("abstract"))
    pair([Trial registration],safe("trial-registration"))
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  }
  let statements()={
    if named{field([Acknowledgements],s("acknowledgements"))}
    heading(numbering:none)[Author Contributions]
    safe("author-contributions")
    heading(numbering:none)[Statements and Declarations]
    for (k,l) in (("ethics",[Ethical considerations]),("consent",[Consent to participate]),("consent-publication",[Consent for publication]),("competing-interests",[Declaration of conflicting interest]),("funding",[Funding statement]),("data-availability",[Data availability])){
      heading(numbering:none,level:2,l)
      if has(safe(k)){safe(k)}
      else if k=="competing-interests" and named and g("no_competing_interests",d:false){[The author(s) declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]}
      else if k=="funding" and named and g("no_funding",d:false){[This research received no specific grant from any funding agency in the public, commercial, or not-for-profit sectors.]}
      else{[Not applicable]}
      parbreak()
    }
    field([AI disclosure],safe("ai-declaration"))
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:16pt)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context block(width:100%,sticky:true,[Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body])
    let a=s("appendix")
    if not a.at("children",default:(a,)).any(x=>x.func()==heading and x.depth==1){heading[Additional material]}
    a
  }
  let body()={s("body");s("tables");s("figures");appendix()}
  let collect(content,source-only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let item=if p==none{(kind:f.kind,n:n,supplement:f.supplement,body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:())}
      else{(kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes)}
      pdf.artifact([#metadata(item)<wmr-art>])
      if not source-only{
        block(width:100%,above:4pt,below:4pt,[#item.supplement #item.n here])
        f
      }
    }
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show table:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<wmr-inline-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let export-art(kind:none,legends:false)=context{
    let items=query(<wmr-art>).map(x=>x.value).filter(x=>kind==none or x.kind==kind)
    for (i,p) in items.enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      if not legends{align(center,p.body)}
      if has(p.title){block(width:100%,above:6pt,below:4pt,[#strong([#p.supplement #p.n.]) #p.title])}
      if has(p.translated){block(p.translated)}
      if has(p.note){block(p.note)}
      p.footnotes
    }
  }
  if mode=="cover"{front();if named{field([Cover letter],s("cover-letter"))};return}
  if mode=="title"{front();return}
  if mode in ("captions","figures"){collect(body(),source-only:true);export-art(kind:if mode=="figures"{image}else{none},legends:mode=="captions");s("figure-legends");return}
  if mode=="supplement"{field([Supplementary material],s("supplementary"));refs();return}
  front()
  abstract()
  collect(body())
  if named{for a in authors{if has(a.at("present_address",default:"")){pair([Present address],[#a.name — #a.present_address])}}}
  statements()
  refs()
  if mode=="complete"{
    context{
      if query(<wmr-art>).len()>0 or has(s("figure-legends")){
        pagebreak(weak:true)
        heading(numbering:none)[Figure and table legends]
        export-art(legends:true)
        s("figure-legends")
      }
    }
    if has(s("supplementary")){pagebreak(weak:true);field([Supplementary material],s("supplementary"))}
    if named and has(s("cover-letter")){pagebreak(weak:true);field([Cover letter],s("cover-letter"))}
  }else{
    field([Additional figure legends],s("figure-legends"))
    if has(s("supplementary")){block[Supplementary material is supplied separately.]}
    if named and has(s("cover-letter")){block[Cover letter is supplied separately.]}
  }
}
