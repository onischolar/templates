#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"complete")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=8.7pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:1.25in,y:1in),numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set par.line(numbering:if mode in ("manuscript","complete","title"){"1"}else{none},numbering-scope:"document",number-clearance:8pt)
  set footnote(numbering:"*")
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set par(first-line-indent:0pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure(numbering:"I",supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:c=>context{
    let n=if c.numbering==none{none}else{c.counter.display(c.numbering)}
    block(width:100%,sticky:true,[#strong([#c.supplement#if n!=none{[ #n]}])#linebreak()#emph(c.body)])
  }
  set table(align:left+top,inset:(x:4pt,y:4pt))
  set footnote.entry(separator:none)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show table.cell:set par.line(numbering:none)
  show figure:set block(above:10pt,below:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:e=>context if not query(<pathologica-table-symbol-note>).any(m=>m.value.loc==e.note.location()) and not query(<pathologica-source-note>).any(m=>m.value==e.note.location()){e}
  let table-body(body,general:none)=context{
    let start=here()
    counter("pathologica-table-symbol").update(0)
    {
      show footnote:f=>{
        counter("pathologica-table-symbol").step()
        context{
          let n=counter("pathologica-table-symbol").get().first()-1
          let mark=numbering("a",n+1)
          [#super(mark)#metadata((loc:f.location(),mark:mark,body:f.body))<pathologica-table-symbol-note>]
        }
      }
      body
    }
    if has(general){block(width:100%,above:lead,[#emph[Note.] #general])}
    context for m in query(selector(<pathologica-table-symbol-note>).after(start).before(here())){
      block(width:100%,above:lead,[#super(m.value.mark) #m.value.body])
    }
  }
  let art-caption(kind,n,t)={
    if n!=none{block(width:100%,sticky:true,strong([#if kind==table{[Table]}else{[Fig.]} #n]))}
    if has(t){block(width:100%,sticky:true,emph(t))}
  }
  show: if mode in ("tables","figures","legends"){it=>it}else{oni-figures.with(layout:p=>context{
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    if p.kind==table{table-body(p.body,general:p.note)}else{p.body}
    if not p.above{p.captions}
    if p.kind!=table and p.note!=none{block(width:100%,above:lead,p.note)}
    p.footnotes
  })}
  let title(t:meta.title)=if has(t){block(width:100%,below:lead,sticky:true,strong(t))}
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let ident()=if named{
    set par(first-line-indent:0pt,leading:1.8pt,spacing:6pt)
    let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
    let orgs=authors.map(units).flatten().dedup()
    let corr=authors.filter(a=>a.at("corresponding",default:false))
    if corr.len()==0{let first=authors.find(a=>has(a.at("email",default:"")));if first!=none{corr=(first,)}}
    for (i,a) in authors.enumerate(){
      if i>0{[, ]}
      a.name
      let ns=units(a).map(u=>str(orgs.position(x=>x==u)+1))
      if ns.len()>0{super(ns.join(","))}
      if has(a.at("orcid",default:"")){[ (#a.orcid)]}
      if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}
    }
    if authors.len()>0{parbreak()}
    for (i,u) in orgs.enumerate(){block([#super(str(i+1)) #u])}
    for a in corr{
      block([Corresponding author: #a.name])
      for v in (a.at("address",default:""),a.at("email",default:""),a.at("phone",default:"")){if has(v){block(v)}}
    }
    for a in authors{if has(a.at("note",default:"")){block([#a.name: #a.note])}}
    section("contact-details",[Correspondence])
    section("author-note",[Author note])
    if has(g("correspondence_fax")){block([Fax: #g("correspondence_fax")])}
    if has(g("correspondence_address")){block([Postal address: #g("correspondence_address")])}
    if has(g("correspondence_phone")){block([Telephone: #g("correspondence_phone")])}
    section("prior-presentation",[Prior presentation])
  }
  let safe(k)=if named{k}else{k+"-blind"}
  let declarations()={
    if named{section("acknowledgements",[Acknowledgments]);section("author-contributions",[Author contributions])}
    for (k,l) in (("conflicts",[Conflicts of interest]),("funding",[Funding]),("ethics",[Ethical consideration]),("consent",[Consent to participate]),("consent-publication",[Consent for publication]),("data-availability",[Data availability])){
      heading(numbering:none,l)
      if has(s(safe(k))){s(safe(k))}
      else if named and k=="conflicts" and g("no_competing_interests",d:false){[No conflicts of interest are declared.]}
      else if named and k=="funding" and g("no_funding",d:false){[No funding was received.]}
      parbreak()
    }
    section(safe("ai-declaration"),[AI use disclosure])
  }
  let abstract()={
    let parts=(("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    let objective=if has(s("abstract-background")) and has(s("abstract-objectives")){[ #s("abstract-background") #s("abstract-objectives") ]}else if has(s("abstract-objectives")){s("abstract-objectives")}else{s("abstract-background")}
    if has(s("abstract")) or has(objective) or parts.any(p=>has(s(p.first()))){
      heading(numbering:none)[Summary]
      if has(s("abstract")){s("abstract");parbreak()}
      if has(objective){if g("abstract_format",d:"structured")=="structured"{[*Objective:* #objective]}else{objective};parbreak()}
      for p in parts{if has(s(p.first())){if g("abstract_format",d:"structured")=="structured"{[*#p.last():* #s(p.first())]}else{s(p.first())};parbreak()}}
    }
    if has(s("trial-registration")){block([*Trial registration:* #s("trial-registration")])}
    if meta.keywords_list.len()>0{block(width:100%,[#emph[Key words:] #meta.keywords_list.join("; ")])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:1.5em)}else{s("bib_manual")}
  }
  let appendix(first-new-page:true,hidden:false)=if has(s("appendix")){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      if not hidden and (i>0 or first-new-page){pagebreak(weak:true)}
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      counter(heading).update((i,0))
      {
        set figure(numbering:n=>letter+"."+str(n))
        show figure.where(kind:table):set figure(numbering:n=>letter+"."+str(n))
        set math.equation(numbering:n=>[(#(letter+"."+str(n)))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>if hidden{pdf.artifact([])}else{block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))}
        if cuts.len()==0{heading[Appendix]}
        oni-run-in-headings(pieces.slice(start,end).join(),levels:(4,5))
      }
    }
  }
  let main-content()={
    let b=s("body")
    let ethics=s(safe("ethics"))
    if has(b) and has(ethics){
      let items=b.at("children",default:(b,))
      let idx=items.position(x=>x.func()==heading and x.depth<=2 and (x.body in ([Methods],[Materials and methods],[Materials and Methods]) or x.body.at("text",default:"") in ("Methods","Materials and methods","Materials and Methods")))
      if idx==none{b}else{items.slice(0,idx+1).join();ethics;parbreak();items.slice(idx+1).join()}
    }else if has(b){b}
    s("tables");s("figures")
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let collect(content,images:true,tables:false,move:false,source-only:false,tail:false)={
    let capture-one(f)=context{
      if (f.kind!=image or not images) and (f.kind!=table or not tables){if not source-only{f};return}
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},caption:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:if graphic-alt(f.body).filter(has).len()>0{graphic-alt(f.body).filter(has).join("; ")}else{f.at("alt",default:none)}))<pathologica-art>])
      if not source-only{
        if move{block(width:100%,above:6pt,below:6pt,[#f.supplement#if n!=none{[ #n]} is supplied #if f.kind==table{[at the end of the manuscript]}else{[separately]}.])}else{f}
      }
    }
    show figure.where(kind:image).or(figure.where(kind:table)):f=>if source-only{pdf.artifact(capture-one(f))}else{capture-one(f)}
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,caption:none,translated:none,note:none,footnotes:none,alt:none))<pathologica-art>]}
        #if tables and not source-only and not tail{block(width:100%,above:6pt,below:6pt,align(center,text("--- insert table about here ---")))}
      ])
      if source-only{
        show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
        set heading(bookmarked:false,outlined:false)
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<pathologica-source-note>])}
        show image:none
        content
      }else{content}
    }else{content}
  }
  let art(kind,display:false)=context{
    let items=query(<pathologica-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if not display and kind==image and items.len()>0{heading(numbering:none)[Figure legends]}
    for (i,x) in items.enumerate(){
      if display{
        if i>0{pagebreak(weak:true)}
        if kind==table{
          art-caption(table,x.n,x.caption)
          align(left,table-body(x.body,general:x.note))
        }else if kind==table and x.n==none and x.caption==none{x.body}
        else{align(center,x.body);if x.n!=none{block(width:100%,strong([Fig. #x.n]))}}
      }else if kind==image and x.caption!=none{art-caption(image,x.n,x.caption)}
      if (not display or kind==table) and x.translated!=none{block(x.translated)}
      if not display and kind!=table and x.note!=none{block(x.note)}
      if (not display or kind==table or mode=="figures") and x.footnotes!=none{x.footnotes}
    }
    if kind==image and not display{section("figure-legends",[Additional figure legends])}
  }
  let running-title()=if has(g("running_title")){block([Running title: #g("running_title")])}
  if mode=="title"{title();running-title();ident();block(g("article_type",d:"Original Article"))}
  else if mode=="cover"{title(t:[Cover letter]);title();ident();if named{s("cover-letter")}}
  else if mode in ("figures","legends","tables"){
    set footnote.entry(separator:none)
    show footnote.entry:e=>if mode=="tables"{none}else{e}
    if mode!="legends"{title(t:if mode=="tables"{[Tables]}else{[Figures]})}
    collect({s("body");s("tables");s("figures")},images:true,tables:true,source-only:true)
    art(if mode=="tables"{table}else{image},display:mode!="legends")
  }
  else if mode=="supplement"{title(t:[Supplemental Digital Content]);title();s("supplement");section("supplement-legends",[Supporting information legends]);refs()}
  else{
    {set par(leading:1.8pt,spacing:6pt);title();running-title();if named{ident()}}
    block(g("article_type",d:"Original Article"))
    if named and authors.len()>0 and (has(s("abstract")) or has(s("body")) or meta.keywords_list.len()>0){pagebreak(weak:true)}
    abstract()
    collect(main-content(),images:true,tables:true,move:true,tail:false)
    declarations()
    refs()
    appendix()
    context if query(<pathologica-art>).any(m=>m.value.kind==table){pagebreak(weak:true);art(table,display:true)}
    context if query(<pathologica-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);art(image)}
    if mode=="complete"{
      context if query(<pathologica-art>).any(m=>m.value.kind==image){pagebreak(weak:true);art(image,display:true)}
      section("supplement",[Supporting information])
      section("supplement-legends",[Supporting information legends])
      if named{section("cover-letter",[Cover letter])}
    }else{
      if has(s("supplement")) or has(s("supplement-legends")){block([Supporting information is supplied separately.])}
      if named and has(s("cover-letter")){block([The cover letter is supplied separately.])}
    }
  }
}
