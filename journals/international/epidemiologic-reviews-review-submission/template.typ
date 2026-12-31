#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],(),[ ])
  let mode=meta.at("document_mode",default:"manuscript")
  let complete=mode=="complete"
  let named=not meta.is_blind and mode in ("manuscript","complete","title-page","cover","biography")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let all-units=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  let alt-plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.func() in ([ ].func(),linebreak,parbreak){" "}else if c.has("children"){c.children.map(alt-plain).join("")}else if c.has("body"){alt-plain(c.body)}else{""}
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular",style:"normal")
  show heading.where(level:1).or(heading.where(level:2)):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):it=>align(left,upper(it.body))
  let plain-heading(c)=c.has("text") or c.func()==[ ].func() or (c.has("children") and c.children.all(plain-heading))
  let sentence-case(c)=if plain-heading(c){
    let words=lower(alt-plain(c))
    let first=words.match(regex("\\p{L}"))
    if first!=none{words.slice(0,first.start)+upper(first.text)+words.slice(first.end)}else{words}
  }else{c}
  show heading.where(level:2):it=>align(left,sentence-case(it.body))
  show heading.where(level:3):it=>[#emph([#it.body#if not alt-plain(it.body).ends-with("."){[.]}])#h(.3em)]
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(style:"italic")
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure:set block(above:15.6pt,below:15.6pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true,below:6pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:15.6pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);oni-run-in-headings(value,levels:(3,));parbreak()}
  let pair(label,value)=if has(value){block(width:100%,[#strong[#label:] #value])}
  let title()=if has(meta.title){block(width:100%,sticky:true,align(center,strong(meta.title)))}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.45in)}else{s("bib_manual")}
  }
  let title-declarations()={field([Acknowledgments],s("acknowledgements"));field([Funding],s("funding"));field([Disclaimer],s("disclaimer"));field([Data availability],s("data-availability"));field([Conflict of interest],s("conflict-of-interest"));field([Author contributions],s("author-contributions"));field([Ethics],s("ethics"));field([Consent],s("consent"))}
  let titlepage(decl:true)={
    title()
    if named {
      for a in authors{let numbers=units(a).map(u=>str(all-units.position(v=>v==u)+1)).join(",");[#a.name#if has(numbers){super(numbers)}#if a.at("corresponding",default:false){super("*")}];parbreak()}
      for (i,u) in all-units.enumerate(){[#super(str(i+1)) #u];parbreak()}
      for a in authors.filter(a=>a.at("corresponding",default:false)){pair([Correspondence],[#a.name#if has(a.at("email",default:"")){[, #a.email]}])}
      pair([Address],g("correspondence_address"));pair([Telephone],g("correspondence_phone"));pair([Word count],g("word_count"));pair([Abstract word count],g("abstract_word_count"));field([Dual lead authorship],s("dual-lead"))
      if decl {title-declarations()}
    }
  }
  let abstract-part()={
    {show figure:it=>block[This figure is not accepted in the abstract; include it in the main manuscript.];show table:it=>block[This table is not accepted in the abstract; include it in the main manuscript.];field([Abstract],s("abstract"))
    }
    pair([Keywords],meta.keywords_list.sorted(key:x=>lower(x)).join("; "))
  }
  let content-body()={
    field([Introduction],s("introduction"))
    field([Methods],s("methods"))
    if has(s("body")){oni-run-in-headings(s("body"),levels:(3,));parbreak()}
    field([Results],s("results"))
    field([Discussion],s("discussion"))
    field([Conclusions],s("conclusions"))
  }
  let art-n(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let record-art(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=art-n(f)
    pdf.artifact([#metadata((kind:f.kind,n:n,lab:if f.numbering!=none{numbering(f.numbering,n)}else{none},numbering:f.numbering,supplement:f.supplement,origin:f.location(),body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<submission-art>])
    if mode not in ("figures","tables") {block(width:100%)[#f.supplement #if f.numbering!=none{numbering(f.numbering,n)} #if f.kind==table{[appears after References.]}else{[has a legend after References; the original image is supplied separately.]}]}
  }
  let record-table(t)=pdf.artifact([#metadata((kind:table,n:none,lab:none,numbering:none,supplement:[Table],origin:none,body:t,title:none,translated:none,note:none,footnotes:none))<submission-art>#if mode not in ("figures","tables") {[Unnumbered table appears after References.]}])


  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let alt-line(body,title)=block(width:100%,above:4pt,align(left,[*Alt text:* #let values=image-alt-values(body).filter(a=>a not in (none,"") and a!=alt-plain(title)).dedup(); #if values.len()==0{[Please add a description of this figure for readers who cannot see it.]}else{values.join("; ")}]))
  let display-note=counter("q-display-note")
  show footnote.entry:e=>context{if not query(<q-display-note>).any(m=>m.value.loc==e.note.location()){e}}
  let display-body(body,key)=context{
    set footnote.entry(separator:none)
    let origin=key
    display-note.update(0)
    {show footnote:f=>context{
      display-note.step()
      context {let n=display-note.get().first();[#metadata((origin:origin,n:n,loc:f.location(),body:f.body))<q-display-note>#super(numbering("a",n))]}
    };body}
    context {for n in query(<q-display-note>).map(m=>m.value).filter(v=>v.origin==origin){block(width:100%,above:4pt,[#super(numbering("a",n.n)) #n.body])}}
  }
  let replay(kind,legends:false,images-only:false)=context{
    for (i,item) in query(<submission-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
      if not legends and (kind==table or i>0 or mode=="manuscript"){pagebreak(weak:true)}
      
      let caption=if item.n!=none {block(width:100%,below:6pt,sticky:kind==table or legends,[#strong[#item.supplement #item.lab.] #if item.title!=none{item.title}])}
      if legends {caption;if kind==image{alt-line(item.body,item.title)}} else if kind==table {display-body({caption;item.body;if item.translated!=none{block(item.translated)};if item.note!=none{block(item.note)};if item.footnotes!=none{item.footnotes}},str(i))} else if images-only {if item.n!=none{block([#item.supplement #item.lab])};align(center,item.body)} else {align(center,item.body);caption;if kind==image{alt-line(item.body,item.title)}}
      if kind!=table and not images-only {
        if item.translated!=none{block(item.translated)}
        if item.note!=none{block(item.note)}
        if item.footnotes!=none{item.footnotes}
      }
    }
  }
  let appendix-body(visible:true)=if has(s("appendix")){
    if visible{pagebreak(weak:true)}
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"Appendix A.1",supplement:[Appendix])
    set figure(numbering:n=>numbering("A.1",counter(heading).get().at(0,default:1),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().at(0,default:1),n))])
    show heading.where(level:1):h=>context{let letter=numbering("A",counter(heading).get().at(0,default:1));counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);if visible{block(width:100%,sticky:true,upper([Appendix #letter. #h.body]))}}
    oni-run-in-headings(s("appendix"),levels:(3,));parbreak()
  }
  let print-appendix()={show figure.where(kind:image):record-art;show figure.where(kind:table):record-art;show table:record-table;appendix-body()}
  let artwork()={
    set footnote.entry(separator:none)
    show footnote.entry:entry=>context{if not query(<source-footnote>).any(m=>m.value==entry.note.location()) and not query(<q-display-note>).any(m=>m.value.loc==entry.note.location()){entry}}
    if mode=="figures"{title()}
    replay(if mode=="figures"{image}else{table},images-only:mode=="figures" and true)
    {
      show figure:f=>if (mode=="figures" and f.kind==image) or (mode=="tables" and f.kind==table){record-art(f)}
      show table:t=>if mode=="tables"{record-table(t)}
      show selector(text).or(raw).or(quote):none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-footnote>])}
      show list:none
      show enum:none
      show parbreak:none
      pdf.artifact({for k in ("introduction","methods","body","results","discussion","conclusions",if mode=="figures"{"figures"}else{"tables"}){s(k)};appendix-body(visible:false)})
    }
  }
  let print-body()={
    show figure.where(kind:image):record-art
    show figure.where(kind:table):record-art
    show table:record-table
    content-body()
    s("figures")
    s("tables")
  }
  let supplement()={
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    counter(footnote).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    field([Supplementary material],s("supplementary"))
    field([Supplementary references],s("supplementary-references"))
  }
  let sup-present=("supplementary","supplementary-references").any(k=>has(s(k)))
  if mode=="title-page"{titlepage()}
  else if mode=="cover" {title();if named{field([Cover letter],s("cover-letter"));}}
  else if mode=="supplement"{title();field([Supplementary material],[]);supplement();refs()}
  else if mode in ("figures","tables") {artwork()}
  else {
    if named{titlepage();if ("abstract","body","methods","introduction").any(k=>has(s(k))){pagebreak(weak:true)}}else{title()}
    abstract-part()
    print-body()
    field([AI use disclosure],s("ai-disclosure"));if has(s("abbreviations")){field([Abbreviations],s("abbreviations"))}
    refs()
    print-appendix()
    replay(table);if complete{replay(image)}else{replay(image,legends:true)};field([Figure legends],s("figure-legends"))
    if sup-present {if complete {pagebreak(weak:true);supplement()}else{block(width:100%)[Supplementary material is submitted separately.]}}
  }
}
