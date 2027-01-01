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
  let venue="Prehospital Emergency Care"
  let structured=true
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in)
  set text(font:("Arial",..latin-sans),size:11pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:14.3pt,spacing:14.3pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(width:100%,above:11pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:11pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:1):it=>upper(it)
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
  show figure.caption:set text(size:11pt)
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
  let title()=if has(meta.title){block(width:100%,below:9pt,text(size:11pt,weight:"bold",style:"italic",align(center,meta.title)))}
  let field(label,v)=if has(v){block(width:100%,[#strong(label) #v])}
  let identity()=if named{
    if people.len()>0{block(width:100%,[*Authors:* #people.enumerate().map(((i,a))=>[#a.name#super(str(i+1))]).join("; ")])}
    if people.len()>0{block([*Author Affiliations:*])}
    for (i,a) in people.enumerate(){
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if has(a.at("present_address",default:"")){details.push("Present address: "+a.present_address)}
      block(width:100%,[#super(str(i+1)) #if details.len()>0{details.join("; ")}])
      if has(a.at("note",default:"")){block(width:100%,a.note)}
    }
    let c=people.find(a=>a.at("corresponding",default:false))
    if c==none{c=people.find(a=>has(a.at("email",default:"")))}
    if c!=none{field([Corresponding author:],c.name);field([Email:],c.at("email",default:""));field([Telephone:],if has(meta.at("correspondence_phone",default:"")){meta.correspondence_phone}else{c.at("phone",default:"")})}
    field([Correspondence address:],meta.at("correspondence_address",default:""));section("Contact details","contact-details")
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:11pt,leading:14.3pt,entry-spacing:14.3pt)}else{s("bib_manual")}
  }
  let private-front()=if named{
    section("Title note","source-note")
    section("Author note","author-note")

  }
  let key(k)=if named{k}else{k+"-blind"}
  let abs-parts=(("abstract-objective","OBJECTIVES"),("abstract-methods","METHODS"),("abstract-results","RESULTS"),("abstract-conclusion","CONCLUSIONS"))
  let abstract-block()={
    if present("abstract") or abs-parts.any(x=>present(x.at(0))){
      align(center,heading(numbering:none)[ABSTRACT]);title()
      s("abstract")
      parbreak()
      for (k,label) in abs-parts{if present(k){if structured{parbreak();[*#label:* #s(k)]}else{[ #s(k)]}}}
      field([Word Count:],meta.at("abstract_word_count",default:""))
    }
  }
  let declarations()={
    let pairs=(("ACKNOWLEDGEMENTS","acknowledgements","no_acknowledgements","None."),("FUNDING SOURCES","funding","no_funding","None."),("DECLARATION OF INTEREST STATEMENT","conflicts","no_conflicts","The authors report there are no competing interests to declare."),("DECLARATION OF GENERATIVE AI IN SCIENTIFIC WRITING","ai-declaration","no_ai","The authors did not use a generative artificial intelligence (AI) tool or service to assist with preparation or editing of this work. The authors take full responsibility for the content of this publication."),("DATA SHARING STATEMENT","data-availability","data_not_applicable","Not applicable."),("AUTHORSHIP STATEMENT","author-contributions","",""))
    for (label,k,param,negative) in pairs{
      if named or k!="acknowledgements"{
        heading(numbering:none,label)
        if present(key(k)){s(key(k));parbreak()}else if named and param!="" and meta.at(param,default:false){block(negative)}
      }
    }
    section("Consent for publication",key("consent-publication"));section("Code availability",key("code-availability"))
  }
  let ethics(nested:false)={
    for (label,k) in (("Ethics approval","ethics"),("Informed consent","consent"),("Trial registration","trial-registration"),("Trial registry URL","trial-registration-url")){
      if present(key(k)){heading(numbering:none,level:if nested{2}else{1},label);s(key(k));parbreak()}
    }
  }
  let manuscript-body()={
    set par(first-line-indent:0pt)
    set heading(numbering:none)
    
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let li=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and lower(number-text(x.body)) in ("limitation","limitations"))
    let ci=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and lower(number-text(x.body)) in ("conclusion","conclusions"))
    let lp=if li!=none{range(li+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}else{ci}
    let limitations()=if present("limitations"){if li==none{section("LIMITATIONS","limitations")}else{s("limitations");parbreak()}}
    for (i,x) in items.enumerate(){
      if stop!=none and i==stop{ethics(nested:true)}
      if lp!=none and i==lp{limitations()}
      x
    }
    if stop==none{ethics(nested:mi!=none)}
    if lp==none{limitations()}
  }
  let title-page()={
    set par(leading:1.65pt,spacing:4pt)
    align(center,heading(numbering:none)[TITLE PAGE]);title();identity();private-front()
    
  }
  let appendix()=if present("appendix"){{set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0);s("appendix")}}
  let main-body()={manuscript-body();s("figures");s("tables")}
  let capture(content,only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<gcan-art>])
        if not only{block(width:100%,[#f.supplement #n is supplied separately.])}
      }
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<gcan-art>]);if not only{[Table is supplied separately.];parbreak()}}
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<gcan-hidden-note>])}
      show heading:set heading(bookmarked:false,outlined:false)
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context{if not query(<joee-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<gcan-hidden-note>).any(m=>m.value==e.note.location()){e}}
  let table-notes(c)=if c==none{()}else if c.func()==footnote{(c.body,)}else if c.has("children"){c.children.map(table-notes).flatten()}else if c.has("body"){table-notes(c.body)}else if c.has("child"){table-notes(c.child)}else{()}
  let art(kind,legends:false,break-first:true)=context{
    let items=query(<gcan-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      if not legends and (break-first or i>0){pagebreak(weak:true)}
      let cap=if x.n!=none or x.title!=none{[#strong([#x.supplement #x.n]) #if x.title!=none{x.title}]}
      if (kind==table or legends) and cap!=none{block(width:100%,below:6pt,sticky:true,cap)}
      if not legends{if kind==table{body-table(x.body)}else{align(center,x.body)}}
      if kind==image and not legends and cap!=none{block(width:100%,above:6pt,cap)}
      if legends or kind==table{if x.translated!=none{block(x.translated)};if x.note!=none{block(x.note)};x.footnotes}
      if legends and kind==table and mode!="complete"{for (j,note) in table-notes(x.body).enumerate(){block([#super(numbering("a",j+1)) #note])}}
    }
  }
  if mode=="title"{title-page();return}
  if mode=="cover"{title();identity();if named{section("Cover letter","cover-letter");section("Declaration of interest","conflicts")};return}
  if mode in ("figures","tables"){capture({main-body();appendix()},only:true);art(if mode=="figures"{image}else{table},break-first:false);return}
  if mode=="supplement"{title();block(venue);identity();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");references();return}
  title-page()
  if present("body") or present("abstract") or abs-parts.any(x=>present(x.first())) {pagebreak(weak:true)}
  abstract-block()
  if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
  if present("body"){pagebreak(weak:true);align(center,heading(numbering:none)[MAIN DOCUMENT]);title()}
  capture(main-body())
  declarations();section("Additional notes","notes");references()
  capture(appendix())
  context{if query(<gcan-art>).len()>0 or present("figure-legends") or present("table-legends"){pagebreak(weak:true);heading(numbering:none)[TABLE CAPTIONS & FIGURE CAPTIONS]}}
  art(table,legends:true);s("table-legends")
  art(image,legends:true);s("figure-legends")
  if mode=="complete"{art(table);art(image);if present("supplement"){pagebreak(weak:true);section("Supplementary material","supplement")};if named{section("Cover letter","cover-letter")}}
  else {
    if named and present("cover-letter"){block([Cover letter is supplied separately.])}
    if present("supplement"){block([Supplementary material is supplied separately.])}
  }
}
