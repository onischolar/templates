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
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set par.line(numbering:if mode in ("manuscript","complete","title"){"1"}else{none},numbering-scope:"document",number-clearance:8pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set par(first-line-indent:0pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure(numbering:"1",supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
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
  show footnote.entry:e=>context if not query(<jalm-table-symbol-note>).any(m=>m.value.loc==e.note.location()) and not query(<jalm-source-note>).any(m=>m.value==e.note.location()){e}
  let table-body(body,general:none)=context{
    let start=here()
    counter("jalm-table-symbol").update(0)
    {
      show footnote:f=>{
        counter("jalm-table-symbol").step()
        context{
          let n=counter("jalm-table-symbol").get().first()-1
          let mark=numbering("a",n+1)
          [#super(emph(mark))#metadata((loc:f.location(),mark:mark,body:f.body))<jalm-table-symbol-note>]
        }
      }
      body
    }
    if has(general){block(width:100%,above:lead,[#emph[Note.] #general])}
    context for m in query(selector(<jalm-table-symbol-note>).after(start).before(here())){
      block(width:100%,above:lead,[#super(emph(m.value.mark)) #m.value.body])
    }
  }
  let art-caption(kind,n,t)={
    if n!=none{block(width:100%,sticky:true,strong([#if kind==table{[Table]}else{[Figure]} #n]))}
    if has(t){block(width:100%,sticky:true,emph(t))}
  }
  show: if mode in ("figures","legends"){it=>it}else{oni-figures.with(layout:p=>context{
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
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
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
      if has(a.at("present_address",default:"")){footnote(numbering:"*",[Present address: #a.present_address])}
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
    if named and (has(s("funding")) or g("no_funding",d:false)){heading(numbering:none)[Funding];if has(s("funding")){s("funding")}else{[No funding was received.]};parbreak()}
    if named and (has(s("conflicts")) or g("no_competing_interests",d:false) or authors.len()>0){
      heading(numbering:none)[Disclosures/Conflict of Interest]
      if has(s("conflicts")){s("conflicts")}else if g("no_competing_interests",d:false){[None declared.]}
      parbreak()
    }else if not named{section("conflicts-blind",[Disclosures/Conflict of Interest])}
    if named{section("author-contributions",[Author Contributions]);section("data-availability",[Data availability])}
    section(safe("ai-declaration"),[AI use disclosure])
    if named{section("acknowledgements",[Acknowledgments])}
  }
  let abstract()={
    let kind=g("article_type",d:"Article")
    let review=kind in ("Review","Mini-Review")
    let group(ks)=ks.filter(k=>has(s(k))).map(s).join([ ])
    let pairs=if review{
      (([BACKGROUND],group(("abstract-background","abstract-objectives"))),([CONTENT],group(("abstract-content","abstract-methods","abstract-results"))),([SUMMARY],group(("abstract-summary","abstract-conclusions"))))
    }else{
      (([BACKGROUND],group(("abstract-background","abstract-objectives"))),([METHODS],group(("abstract-methods",))),([RESULTS],group(("abstract-results","abstract-content"))),([CONCLUSIONS],group(("abstract-conclusions","abstract-summary"))))
    }
    if has(s("abstract")) or pairs.any(p=>has(p.last())){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for p in pairs{if has(p.last()){[*#p.first():* #p.last()];parbreak()}}
    }
    if has(s("trial-registration")){block([*Trial registration:* #s("trial-registration")])}
    section("impact-statement",[Impact Statement])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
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
    if has(b) and (has(ethics) or has(s(safe("consent"))) or has(s(safe("consent-publication")))){
      let items=b.at("children",default:(b,))
      let idx=items.position(x=>x.func()==heading and x.depth<=2 and (x.body in ([Methods],[Materials and methods],[Materials and Methods]) or x.body.at("text",default:"") in ("Methods","Materials and methods","Materials and Methods")))
      if idx==none{b;ethics;parbreak();s(safe("consent"));parbreak();s(safe("consent-publication"))}else{items.slice(0,idx+1).join();ethics;parbreak();s(safe("consent"));parbreak();s(safe("consent-publication"));parbreak();items.slice(idx+1).join()}
    }else if has(b){b}
    section("questions-to-consider",[Questions to Consider]);section("educational-points",[Educational Points]);s("tables");s("figures")
  }
  let alt-text(c)=if c==none{""}else if c.has("text"){c.text}else if c.has("children"){c.children.map(alt-text).join("")}else if c.has("body"){alt-text(c.body)}else{""}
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
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},caption:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:if graphic-alt(f.body).filter(a=>has(a) and a!=alt-text(if p==none{none}else{p.title})).len()>0{graphic-alt(f.body).filter(a=>has(a) and a!=alt-text(if p==none{none}else{p.title})).join("; ")}else{let v=f.at("alt",default:none);if has(v) and v!=alt-text(if p==none{none}else{p.title}){v}else{none}}))<jalm-art>])
      if not source-only{
        if move{block(width:100%,above:6pt,below:6pt,[#f.supplement#if n!=none{[ #n]} is supplied #if f.kind==table{[at the end of the manuscript]}else{[separately]}.])}else{f}
      }
    }
    show figure.where(kind:image).or(figure.where(kind:table)):f=>if source-only{pdf.artifact(capture-one(f))}else{capture-one(f)}
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,caption:none,translated:none,note:none,footnotes:none,alt:none))<jalm-art>]}
        #if tables and not source-only and not tail{block(width:100%,above:6pt,below:6pt,align(center,text("--- insert table about here ---")))}
      ])
      if source-only{
        show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
        set heading(bookmarked:false,outlined:false)
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<jalm-source-note>])}
        show image:none
        content
      }else{content}
    }else{content}
  }
  let art(kind,display:false)=context{
    let items=query(<jalm-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if not display and kind==image and items.len()>0{heading(numbering:none)[Figure legends]}
    for (i,x) in items.enumerate(){
      if display{
        if i>0{pagebreak(weak:true)}
        if kind==table{
          art-caption(table,x.n,x.caption)
          align(left,table-body(x.body,general:x.note))
        }else{align(center,x.body);if x.n!=none{block(width:100%,strong([Figure #x.n]))}}
      }else if kind==image and x.caption!=none{art-caption(image,x.n,x.caption);block(width:100%,above:4pt,[*Alt text:* #if has(x.alt){x.alt}else{[Please provide a meaningful description of this figure.]}])}
      if (not display or kind==table) and x.translated!=none{block(x.translated)}
      if not display and kind!=table and x.note!=none{block(x.note)}
      if (not display or kind==table or mode=="figures") and x.footnotes!=none{x.footnotes}
    }
    if kind==image and not display{section("figure-legends",[Additional figure legends])}
  }
  let running-title()=if has(g("running_title")){block([Running head: #g("running_title")])}
  let coverpage()={
    title();running-title();ident();block(g("article_type",d:"Article"))
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join("; ")])}
    for (l,k) in (([Word count],"word_count"),([Number of figures],"figure_count"),([Number of tables],"table_count")){if has(g(k)){block([#l: #g(k)])}}
    section("abbreviations",[Abbreviations])
    section("human-genes",[Human Genes])
  }
  if mode=="title"{coverpage()}
  else if mode=="cover"{title(t:[Cover letter]);title();ident();if named{s("cover-letter")}}
  else if mode in ("figures","legends"){
    set footnote.entry(separator:none)
    if mode=="figures"{title(t:[Figures])}
    collect({s("body");s("tables");s("figures")},images:true,tables:false,source-only:true)
    art(image,display:mode=="figures")
  }
  else if mode=="supplement"{title(t:[Supplemental Digital Content]);title();appendix();s("supplement");section("supplement-legends",[Supplemental legends]);refs()}
  else{
    coverpage()
    if has(s("abstract")) or has(s("abstract-background")) or has(s("abstract-objectives")) or has(s("abstract-results")) or has(s("body")){pagebreak(weak:true)}
    if g("article_type",d:"Article") not in ("Case Study","Opinion","Letter to the Editor") or mode=="complete"{abstract()}
    else if ("abstract","abstract-background","abstract-objectives","abstract-methods","abstract-results","abstract-conclusions","abstract-content","abstract-summary","impact-statement").any(k=>has(s(k))){block([An abstract and impact statement are not included for this article type.])}
    collect(main-content(),images:true,tables:true,move:true,tail:false)
    declarations()
    refs()
    context if query(<jalm-art>).any(m=>m.value.kind==table){pagebreak(weak:true);art(table,display:true)}
    context if query(<jalm-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);art(image)}
    if mode=="complete"{
      context if query(<jalm-art>).any(m=>m.value.kind==image){pagebreak(weak:true);art(image,display:true)}
      appendix()
      section("supplement",[Supporting information])
      section("supplement-legends",[Supporting information legends])
      if named{section("cover-letter",[Cover letter])}
    }else{
      if has(s("appendix")) or has(s("supplement")) or has(s("supplement-legends")){block(if g("article_type",d:"Article") in ("Case Study","Opinion","Letter to the Editor"){[Appendices and supplemental material are not accepted for this article type.]}else{[Appendices and supplemental material are supplied separately.]})}
      if named and has(s("cover-letter")){block([The cover letter is supplied separately.])}
    }
  }
}
