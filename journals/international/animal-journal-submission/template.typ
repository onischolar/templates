#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, default: none) = meta.at(k, default: default)
  let slot(k) = slots.at(if meta.is_blind and k in ("data-availability","competing-interests","ai-declaration","ethics-statement"){k+"-blind"}else{k}, default: none)
  let has(k) = slot(k) not in (none, [], [ ])


  let mode=get("document_mode",default:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let unit(u)=if u.at("name_en",default:"")!=""{u.name_en}else{u.at("name",default:"")}
  let units(a)=a.at("affiliation_list",default:()).map(unit).filter(x=>x!="").dedup()
  let all-units=authors.map(units).flatten().dedup()
  let part(k,h,allow:true)=if allow and has(k){heading(numbering:none,outlined:false,h);slot(k);parbreak()}
  let field(k,h)=if get(k,default:"")!=""{[#strong(h) #get(k)];parbreak()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1")
  set text(font:("Arial",)+latin-sans,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-clearance:7pt) if get("line_numbers",default:true) and mode in ("manuscript","review-copy")
  show selector(table).or(figure,footnote.entry):set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic",weight:"regular")
  show heading.where(level:3).or(heading.where(level:4),heading.where(level:5),heading.where(level:6)):set text(weight:"regular",style:"italic")
  show heading:set block(above:20pt,below:10pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:set par(justify:false)
  set table(align:(x,y)=>if x==0{left+top}else{right+top},inset:4pt,stroke:(x,y)=>if y==0{(top:0.8pt,bottom:0.5pt)}else{none})
  show table.cell:set text(size:11pt)
  show table.cell:set par(leading:2pt,spacing:5pt)
  let initialized(name)={
    let ns=name.split(" ").filter(x=>x!="")
    let tail=if ns.len()>1 and ns.last() in ("Jr","Jr.","Sr","Sr.","II","III"){2}else{1}
    if ns.len()<=tail{name}else{ns.slice(0,ns.len()-tail).map(w=>w.split("-").map(x=>if x==""{""}else{x.clusters().first()+"."}).join("-")).join("")+" "+ns.slice(ns.len()-tail).join(" ")}
  }
  let title()={
    if meta.title!=""{let at=get("article_type",default:"Research article");let pre=if at=="Research article"{""}else{at+": "};let title=if pre=="" or lower(meta.title).starts-with(lower(at+":")) or lower(meta.title).starts-with("animal board invited review:"){meta.title}else{pre+meta.title};block(width:100%,below:12pt,text(size:12pt,weight:"bold",title))}
    if named and authors.len()>0{
      block(width:100%,authors.map(a=>[#initialized(a.name)#if units(a).len()>0{super(units(a).map(u=>numbering("a",all-units.position(x=>x==u)+1)).join(","))}#if a.at("present_address",default:"")!=""{footnote([Present address: #a.present_address])}]).join(", "))
      for (i,u) in all-units.enumerate(){[#super(numbering("a",i+1)) #emph(u)];parbreak()}
      let contact=authors.find(a=>a.at("corresponding",default:false))
      if contact==none{contact=authors.find(a=>a.at("email",default:"")!="")}
      if contact!=none{block([Corresponding author: #contact.name. #if contact.at("email",default:"")!=""{[E-mail: #link("mailto:"+contact.email,contact.email)]}])}
    }
  }
  let contributions()=if named and has("author-contributions"){heading(numbering:none)[Author contributions];slot("author-contributions")}
  let manuscript-head()={
    part("abstract","Abstract")
    if meta.keywords_list.len()>0{[*Keywords:* #meta.keywords_list.join("; ")];parbreak()}
    if has("implications"){part("implications","Implications")}
  }
  let manuscript-content()={
    {
      show selector(table).or(figure,footnote.entry):set par.line(numbering:none)
      if mode=="manuscript"{{show footnote.entry:none;show footnote:f=>context{pdf.artifact([#metadata(f.location())<animal-body-note>]);[ [Footnote text: #f.body] ]};slot("body")}}else{slot("body")}
      slot("tables");slot("figures")
    }
  }
  let manuscript-tail()={
    for (k,label) in (("ethics-statement",[Ethics approval]),("data-availability",[Data and model availability statement]),("ai-declaration",[Declaration of generative AI and AI-assisted technologies in the writing process])){
      heading(numbering:none,label)
      if has(k){slot(k);parbreak()}
    }
    if named{
      heading(numbering:none)[Author ORCIDs]
      for a in authors{if a.at("orcid",default:"")!=""{block([#a.name: #a.orcid])}}
    }
    heading(numbering:none)[Declaration of interest]
    if has("competing-interests"){slot("competing-interests")}else if get("no_competing_interests",default:false){[The authors declare no competing interests.]}
    if named{part("acknowledgements","Acknowledgements");heading(numbering:none)[Financial support statement];if has("funding"){slot("funding");parbreak()}}
    if has("appendix") or has("supporting-information"){[Supplementary material is supplied separately.];parbreak()}
    if has("highlights"){[Highlights are supplied separately.];parbreak()}
    if named and has("author-contributions"){[Author contributions are supplied separately.];parbreak()}
  }
  let references()={
    if has("bibliography") or has("bib_manual"){
      heading(numbering:none)[References]
      if has("bibliography"){render-bib(slot("bibliography"),size:11pt,leading:14.3pt,entry-spacing:14.3pt)}else{slot("bib_manual")}
    }
  }
  let support()={
    set heading(numbering:"S1.1")
    set figure(numbering:"S1")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    part("appendix","Appendix");part("supporting-information","Supplementary material")
  }
  let capture-art(content,source-only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let body=if p==none{f.body}else{p.body}
      let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:body,title:title,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes},alt:f.at("alt",default:none)))<bib-art>])
      if not source-only{
        block(width:100%,align(center,text(style:"italic",[#f.supplement #n #if f.kind==image{[is supplied separately.]}else{[appears after the text.]}])))
      }
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none,alt:none))<bib-art>#if not source-only{block(width:100%,align(center,text(style:"italic",[Table appears after the text.])))}])
    show image:i=>pdf.artifact([#metadata((kind:image,n:none,supplement:[Figure],body:i,title:none,note:none,translated:none,footnotes:none,alt:i.at("alt",default:none)))<bib-art>#if not source-only{block(width:100%,align(center,text(style:"italic",[Figure artwork appears after the text.])))}])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<bib-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let table-body(body)=context{
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=str(counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context{
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  let deferred(k,legends:false,images-only:false)=context{
    let items=query(<bib-art>).map(m=>m.value).filter(x=>x.kind==k)
    if legends and items.any(x=>x.title!=none){pagebreak(weak:true);heading(numbering:none)[Figure legends]}
    for (i,x) in items.enumerate(){
      let cap=if x.n!=none or x.title!=none{[#strong[#if k==image{[Fig.]}else{x.supplement} #x.n.] #if x.title!=none{x.title}]}
      if not legends and (i>0 or mode=="manuscript"){pagebreak(weak:true)}
      if k==table{
        if cap!=none{block(width:100%,sticky:true,below:5pt,cap)}
        table-body(x.body)
      }else if not legends{
        if x.n!=none and not images-only{
          set figure(supplement:x.supplement,numbering:_=>x.n,alt:x.alt)
          oni-figure(x.body,kind:image,caption:x.title)
        }else{align(center,x.body)}
      }else if cap!=none{block(width:100%,cap)}
      if not images-only{
        if x.translated!=none{x.translated}
        if x.note!=none{x.note}
        if x.footnotes!=none{x.footnotes}
      }
    }
  }
  set footnote.entry(separator:none) if mode in ("figures-file","tables-file")
  show footnote.entry:e=>context{if not query(<bib-hidden-note>).any(m=>m.value==e.note.location()) and not query(<animal-body-note>).any(m=>m.value==e.note.location()) and not query(<export-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  if mode in ("figures-file","tables-file"){
    capture-art({for k in ("abstract","implications","body","tables","figures"){slot(k)}},source-only:true)
    deferred(if mode=="tables-file"{table}else{image},images-only:mode=="figures-file")
  }else if mode=="highlights"{part("highlights","Highlights")}
  else if mode=="author-contributions"{contributions()}
  else if mode=="supplement"{
    set par(leading:1.8pt,spacing:1.8pt)
    title();block([animal]);support()
    if has("bibliography"){heading(numbering:none)[References];render-bib(slot("bibliography"),size:11pt,leading:1.65pt,entry-spacing:2pt)}
  }
  else{
    title()
    if mode=="review-copy"{
      manuscript-head();manuscript-content();manuscript-tail();references();part("figure-legends","Figure legends");support();part("highlights","Highlights");contributions()
    }else{
      capture-art({manuscript-head();manuscript-content()})
      manuscript-tail();references()
      {set par.line(numbering:none);deferred(table)}
      deferred(image,legends:true)
      part("figure-legends","Additional figure captions")
    }
  }
}
