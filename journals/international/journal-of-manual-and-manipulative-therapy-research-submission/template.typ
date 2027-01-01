#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=meta.at("document_part",default:"main")
  let venue="Journal of Manual & Manipulative Therapy"
  let structured=true
  let article-label="Research Article"
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  show selector(figure).or(footnote.entry,raw,table):set par.line(numbering:none)
  set text(font:latin-sans,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:11pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):it=>underline(upper(it))
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  show heading.where(level:5):set text(weight:"regular")
  set footnote(numbering:"1")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:3pt,spacing:4pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
  show figure.caption:set text(size:12pt)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  let body-table(body)=context{
    let start=here()
    counter("joee-table-note").update(0)
    {
      show footnote:f=>{
        counter("joee-table-note").step()
        context{let mark=numbering("a",counter("joee-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<joee-table-note>]}
      }
      body
    }
    context{for m in query(selector(<joee-table-note>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}}
  }
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:9pt,text(size:14pt,weight:"bold",meta.title))}
  let field(label,v)=if has(v){block(width:100%,[#strong(label) #v])}
  let identity()=if named{
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if has(a.at("present_address",default:"")){details.push("Present address: "+a.present_address)}
      block(width:100%,[#strong(a.name)#if has(a.at("degree",default:"")){[, #a.degree]}#if details.len()>0{[: #details.join("; ")]}])
      if has(a.at("note",default:"")){block(width:100%,a.note)}
    }
    let c=people.find(a=>a.at("corresponding",default:false))
    if c==none{c=people.find(a=>has(a.at("email",default:"")))}
    if c!=none{field([Corresponding author:],c.name);field([Email:],c.at("email",default:""));field([Telephone:],if has(meta.at("correspondence_phone",default:"")){meta.correspondence_phone}else{c.at("phone",default:"")})}
    field([Correspondence address:],meta.at("correspondence_address",default:""));section("Contact details","contact-details")
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:15.6pt)}else{s("bib_manual")}
  }
  let private-front()=if named{
    section("Title note","source-note")
    section("Author note","author-note")

  }
  let key(k)=if named{k}else{k+"-blind"}
  let abs-parts=(("abstract-background","Background"),("abstract-objective","Objectives"),("abstract-methods","Methods"),("abstract-results","Results"),("abstract-conclusion","Conclusion"),("abstract-impact","Impact"))
  let abstract-block()={
    if present("abstract") or abs-parts.any(x=>present(x.at(0))){
      heading(numbering:none)[Abstract]
      s("abstract")
      parbreak()
      for (k,label) in abs-parts{if present(k){if structured{parbreak();[*#label:* #s(k)]}else{[ #s(k)]}}}
      
    }
  }
  let declarations()={
    if present(key("conflicts")){section("Disclosure statement",key("conflicts"))}else if present("body"){heading(numbering:none)[Disclosure statement]}
    for (label,k) in (("Funding","funding"),("Data availability","data-availability"),("Author contributions","author-contributions"),("Consent for publication","consent-publication"),("Code availability","code-availability")){section(label,key(k))}
    if named{section("Notes on contributors","biography")}
  }
  let trial()={
    if present(key("trial-registration")) or present(key("trial-registration-url")){
      block([*Trial registration:* #s(key("trial-registration")) #if present(key("trial-registration-url")){s(key("trial-registration-url"))}])
    }
  }
  let ethics(k,nested:false)={
    for (label,field) in (("Ethics approval",key("ethics")),("Informed consent",key("consent")),("Trial registration",key("trial-registration")),("Trial registry URL",key("trial-registration-url")),("AI use declaration",k)){
      if present(field){heading(numbering:none,level:if nested{2}else{1},label);s(field);parbreak()}
    }
  }
  let manuscript-body()={
    set par.line(numbering:if meta.at("line_numbers",default:true) and mode in ("main","complete","separate"){"1"}else{none},numbering-scope:"document",number-margin:left,number-align:right,number-clearance:12pt)
    show heading:set par.line(numbering:none)
    set par(first-line-indent:0pt)
    set heading(numbering:none)
    let key=if named{"ai-declaration"}else{"ai-declaration-blind"}
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    for (i,x) in items.enumerate(){
      if stop!=none and i==stop{ethics(key,nested:true)}
      x
    }
    if stop==none{ethics(key,nested:mi!=none)}
  }
  let title-page()={
    title();block(article-label);identity();private-front()
    for (label,k) in (([Word count of manuscript (excluding abstract, tables, figures and references):],"word_count"),([Abstract word count:],"abstract_word_count"),([Number of tables:],"table_count"),([Number of figures:],"figure_count")){field(label,meta.at(k,default:""))}
    
    if not named{section("Title note","source-note-blind")}
  }
  let appendix()=if present("appendix"){{set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0);s("appendix")}}
  let main-body()={manuscript-body();s("figures");s("tables")}
  let capture(content,only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<gcan-art>])
        if not only{block(width:100%,[Insert #f.supplement #n here — #if f.kind==table{[appears after the references and appendices.]}else if mode=="separate"{[supplied separately.]}else{[appears at the end of the manuscript.]}])}
      }
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<gcan-art>]);if not only{[Table appears after the references.];parbreak()}}
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<gcan-hidden-note>])}
      show heading:set heading(bookmarked:false,outlined:false)
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context{if not query(<joee-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<gcan-hidden-note>).any(m=>m.value==e.note.location()){e}}
  let art(kind,legends:false,break-first:true)=context{
    let items=query(<gcan-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      if not legends and (break-first or i>0){pagebreak(weak:true)}
      let cap=if x.n!=none or x.title!=none{[#strong([#x.supplement #x.n]) #if x.title!=none{x.title}]}
      if kind==table and cap!=none{block(width:100%,below:6pt,sticky:true,cap)}
      if kind==table{body-table(x.body)}else if not legends{align(center,x.body)}
      if kind==image and legends and cap!=none{block(width:100%,above:6pt,cap)}
      if legends or kind==table{if x.translated!=none{block(x.translated)};if x.note!=none{block(x.note)};x.footnotes}
    }
  }
  if mode=="title"{title-page();return}
  if mode=="cover"{title();identity();if named{section("Cover letter","cover-letter");section("Declaration of interest","conflicts")};return}
  if mode=="figures"{capture({main-body();appendix()},only:true);art(image,break-first:false);return}
  if mode=="supplement"{title();block(venue);identity();heading(numbering:none)[Online Resource];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");references();return}
  title-page()
  if present("body") or present("abstract") or abs-parts.any(x=>present(x.first())) {pagebreak(weak:true)}
  abstract-block();trial()
  if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
  if present("body"){pagebreak(weak:true)}
  capture(main-body())
  if named{section("Acknowledgements","acknowledgements")}
  if named and present("cover-letter"){if mode=="complete"{section("Cover letter","cover-letter")}else{block([Cover letter is supplied separately.])}}
  declarations();section("Additional notes","notes");references()
  capture(appendix())
  art(table)
  context{if query(<gcan-art>).any(m=>m.value.kind==image) or present("figure-legends"){pagebreak(weak:true);heading(numbering:none)[Figure legends]}}
  art(image,legends:true);s("figure-legends");section("Table legends","table-legends")
  if mode in ("main","complete"){art(image)}
  if mode=="complete"{if present("supplement"){pagebreak(weak:true);section("Online Resource","supplement")}}
  else if present("supplement"){block([Online Resource supplementary material is supplied separately.])}
}
