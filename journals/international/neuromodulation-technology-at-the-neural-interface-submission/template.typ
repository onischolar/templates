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
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:style-size,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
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
  show footnote.entry:e=>context if not query(<table-note-local>).any(m=>m.value.loc==e.note.location()) and not query(<neuro-source-note>).any(m=>m.value==e.note.location()){e}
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
  let contact()=if named{
    let c=authors.filter(a=>a.at("corresponding",default:false))
    if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
    for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""))}
    field([Address:],g("correspondence_address"));field([Business telephone:],g("correspondence_phone"));field([Mobile:],g("correspondence_mobile"));field([Fax:],g("correspondence_fax"))
  }
  let signatures()=if named{
    let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
    let orgs=authors.map(units).flatten().dedup()
    let degrees=str(g("author_degrees")).split(regex("\\s*;\\s*"))
    for (i,a) in authors.enumerate(){[#a.name#if has(degrees.at(i,default:"")){[, #degrees.at(i)]}#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}];parbreak();field([Present address:],a.at("present_address",default:""));field([ORCID:],a.at("orcid",default:""))}
    if degrees.len()>authors.len(){field([Additional academic degrees:],degrees.slice(authors.len()).filter(has).join("; "))}
    for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
    part("author-addresses",[Authors' addresses])
  }
  let title-page()={
    set par(spacing:0pt)
    show heading:set block(above:6pt,below:6pt)
    field([Article type:],(research:[Research Article],review:[Review Article],case:[Clinical Letter — Case Report],technical:[Clinical Letter — Technical Note],letter:[Letter to the Editor]).at(article))
    title();field([Running title:],g("short_title"));signatures()
    if named{
      if has(s("funding")){declaration("funding",[Funding])}else if g("funding_status",default:false){field([Funding:],[This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.])}
      declaration("author-contributions",[Authorship statement]);part("author-approval",[Author approval])
      if has(s("conflict-of-interest")){declaration("conflict-of-interest",[Conflict of Interest Statement])}else if g("no_conflict",default:false){field([Conflict of Interest Statement:],[The authors declare no conflicts of interest.])}
      contact()
    }
  }
  let body-title()=if has(meta.title){block(width:100%,sticky:true,below:lead,[#strong(meta.title)#if has(s("abbreviations")){footnote(s("abbreviations"))}])}
  let abstract()={
    let parts=((("abstract-background","abstract-objectives"),[Objectives]),(("abstract-methods",),[Materials and Methods]),(("abstract-results",),[Results]),(("abstract-conclusions",),[Conclusions]))
    let full=article in ("research","review")
    if not full and mode!="complete"{
      if has(s("abstract")) or parts.any(p=>p.first().any(k=>has(s(k)))) or has(safe("trial-registration")){[Clinical letters do not include an abstract; the complete copy retains it.];parbreak()}
      if meta.keywords_list.len()>0{[Clinical letters do not include keywords; the complete copy retains them.];parbreak()}
      return
    }
    if has(s("abstract")) or parts.any(p=>p.first().any(k=>has(s(k)))) or has(safe("trial-registration")){
      heading(numbering:none,[Abstract]);if has(s("abstract")){s("abstract");parbreak()}
      for (ks,l) in parts{field([#l:],ks.map(s).filter(has).join([ ]))}
      field([Trial registration:],safe("trial-registration"))
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  let body()={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let m=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","material and methods"))
    let ethics()={declaration("ethics",[Ethics approval],level:2);declaration("consent",[Consent],level:2)}
    if m!=none{
      let n=nodes.slice(m+1).position(e=>e.func()==heading and e.depth==1);let stop=if n==none{nodes.len()}else{m+1+n}
      nodes.slice(0,m+1).join();ethics();nodes.slice(m+1,stop).join();nodes.slice(stop).join()
    }else{nodes.join();parbreak();if has(safe("ethics")) or has(safe("consent")){heading(numbering:none,[Materials and Methods]);ethics()}}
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
    part("supplementary",[Supplementary Data]);part("supplementary-references",[Supplementary references])
  }
  let graphical()=if has(s("graphical-abstract")){heading(numbering:none,[Graphical Abstract]);s("graphical-abstract");parbreak()}
  let art-only(kind)=context{
    {
      show figure.where(kind:image).or(figure.where(kind:table)):f=>context{let p=oni-parts(f);let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p};let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))};pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<neuro-art>])}
      show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<neuro-art>])
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<neuro-source-note>])}
      body();appendix()
    }
    context for (i,p) in query(<neuro-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if i>0{pagebreak(weak:true)}
      if p.n!=none or p.title!=none{block(width:100%,sticky:true,[#strong(if p.n!=none{[#p.supplement #p.n.]}else{[]}) #p.title])}
      if kind==table{table-body(p.body)}else{align(center,p.body)}
      if p.translated!=none{block(p.translated)};if p.note!=none{block(p.note)};p.footnotes
    }
  }
  if mode=="title"{title-page()}
  else if mode=="cover"{if named{title();part("cover-letter",[Cover letter]);part("author-approval",[Authorship and contributorship]);part("disclosure-form",[Conflict of interest disclosure]);contact()}}
  else if mode=="supplement"{title();supplementary();refs()}
  else if mode=="graphical-abstract"{graphical()}
  else if mode=="figures"{art-only(image)}else if mode=="tables"{art-only(table)}
  else{
    if named{title-page();if has(s("body")) or has(s("abstract")) or has(s("abstract-background")) or has(s("abstract-objectives")){pagebreak(weak:true);body-title()}}else{body-title()}
    abstract();body();appendix()
    if not named{declaration("funding",[Funding]);declaration("author-contributions",[Authorship statement]);declaration("conflict-of-interest",[Conflict of Interest Statement])}
    declaration("data-availability",[Data availability]);if named{part("acknowledgements",[Acknowledgements])}
    declaration("ai-disclosure",[Declaration of generative AI and AI-assisted technologies in the manuscript preparation process])
    refs();part("supplementary-legends",[Supplementary Data legends])
    if mode=="complete"{if has(s("graphical-abstract")){pagebreak(weak:true);graphical()};if has(s("supplementary")) or has(s("supplementary-references")){pagebreak(weak:true);supplementary()};if named{part("cover-letter",[Cover letter]);part("disclosure-form",[Conflict of interest disclosure])}}
    else{if has(s("graphical-abstract")){[Graphical abstract is supplied separately.];parbreak()};if has(s("supplementary")) or has(s("supplementary-references")){[Supplementary Data is supplied separately.];parbreak()};if named and (has(s("cover-letter")) or has(s("disclosure-form"))){[The cover letter or disclosure form is supplied separately.];parbreak()}}
  }
}
