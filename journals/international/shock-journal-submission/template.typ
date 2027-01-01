#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let g(k,default:"")=meta.at(k,default:default)
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",default:"main")
  let article=g("article_type",default:"research")
  let style-size=12pt
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:style-size,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:style-size,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(left)
  set figure.caption(separator:[. ])
  set figure(gap:6pt)
  set table(inset:(x:4pt,y:5pt),align:left+top)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  let table-body(body)=context{
    let start=here()
    counter("table-note-local").update(0)
    {
      show footnote:f=>{
        counter("table-note-local").step()
        context{let mark=numbering("a",counter("table-note-local").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<table-note-local>]}
      }
      body
    }
    context for m in query(selector(<table-note-local>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
  }
  show footnote.entry:e=>context if not query(<table-note-local>).any(m=>m.value.loc==e.note.location()){e}
  show:oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{table-body(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })

  let field(label,v)=if has(v){[#strong(label) #v];parbreak()}
  let part(k,label,level:1)=if has(s(k)){
    let v=s(k)
    if not v.at("children",default:(v,)).any(e=>e.func()==heading and e.depth==level){heading(level:level,numbering:none,label)}
    v;parbreak()
  }
  let safe(k)=s(if named{k}else{k+"-blind"})
  let declaration(k,label,level:1)=if has(safe(k)){heading(level:level,numbering:none,label);safe(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,sticky:true,below:lead,strong(meta.title))}
  let signatures()=if named{
    let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
    let orgs=authors.map(units).flatten().dedup()
    for a in authors{[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}];parbreak();field([Present address:],a.at("present_address",default:""))}
    for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
    let c=authors.filter(a=>a.at("corresponding",default:false))
    if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
    for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""))}
    field([Address:],g("correspondence_address"));field([Telephone:],g("correspondence_phone"));field([Fax:],g("correspondence_fax"))
    part("author-addresses",[Authors' addresses])
  }
  let title-page()={
    title();field([Article type:],(research:[Research Article],review:[Review Article],commentary:[Commentary],brief:[Brief Report],letter:[Letter to the Editor]).at(article))
    field([Running head:],g("short_title"));signatures();declaration("funding",[Funding disclosure]);declaration("conflict-of-interest",[Conflicts of interest])
  }
  let abstract()={
    let v=("abstract","abstract-background","abstract-objectives","abstract-methods","abstract-results","abstract-conclusions").map(s).filter(has).join([ ])
    if article=="brief" or article=="letter"{
      if article=="brief" and (has(s("summary")) or has(v)){heading(numbering:none,[Summary]);s("summary");if has(v){v};parbreak()}
      else if has(v){if mode=="complete"{heading(numbering:none,[Abstract]);v}else{[This article type does not include an abstract.]};parbreak()}
    }else{if has(v){heading(numbering:none,[Abstract]);v;parbreak()};part("summary",[Summary])}
    if meta.keywords_list.len()>0{field([Key Words:],meta.keywords_list.join("; "))}
  }
  let body()={
    if has(s("abbreviations")){footnote(s("abbreviations"))}
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let m=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","material and methods"))
    let ethics()={declaration("ethics",[Ethics approval],level:2);declaration("consent",[Consent],level:2)}
    let ai()=declaration("ai-disclosure",[Use of artificial intelligence],level:2)
    if m!=none{
      let n=nodes.slice(m+1).position(e=>e.func()==heading and e.depth==1);let stop=if n==none{nodes.len()}else{m+1+n}
      nodes.slice(0,m+1).join();ethics();nodes.slice(m+1,stop).join();ai();nodes.slice(stop).join()
    }else{nodes.join();parbreak();ethics();ai()}
    s("tables");s("figures");part("figure-legends",[Figure Legends])
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0);set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())})
    s("appendix")
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){heading(numbering:none,[References]);if has(s("bibliography")){render-bib(s("bibliography"),size:style-size,leading:lead,entry-spacing:lead)}else{s("bib_manual")}}
  let supplementary()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    part("supplementary",[Supplemental Digital Content]);part("supplementary-legends",[Supplemental Digital Content Legends]);part("supplementary-references",[Supplementary references])
  }
  if mode=="title"{title-page()}
  else if mode=="cover"{if named{title();part("cover-letter",[Cover letter]);signatures()}}
  else if mode=="supplement"{title();if named{signatures()};supplementary();refs()}
  else{
    title-page();if has(meta.title){pagebreak(weak:true)};abstract();if has(s("body")){pagebreak(weak:true)}
    if article=="brief"{show heading:h=>block(above:lead,below:lead,h.body);body()}else{body()};appendix()
    declaration("data-availability",[Data availability]);declaration("author-contributions",[Author contributions])
    if named{part("acknowledgements",[Acknowledgments])}
    refs()
    if mode=="complete"{supplementary();if named{part("cover-letter",[Cover letter])}}
    else{
      if article=="brief" and (has(s("supplementary")) or has(s("supplementary-legends")) or has(s("supplementary-references"))){[Brief Reports do not include supplemental material.];parbreak()}
      else{part("supplementary-legends",[Supplemental Digital Content Legends]);if has(s("supplementary")) or has(s("supplementary-references")){[Supplemental Digital Content is supplied separately.];parbreak()}}
      if named and has(s("cover-letter")){[Cover letter is supplied separately.];parbreak()}
    }
  }
}
