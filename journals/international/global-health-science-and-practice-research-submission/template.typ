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
  let revised=meta.at("submission_stage",default:"initial")=="revision"
  let venue="Global Health: Science and Practice"
    set document(title:meta.title,author:people.map(a=>a.name))
  let lead=15.6pt
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right) if meta.at("line_numbers",default:true) and mode in ("main","complete")
  show table:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show raw:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:11pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:4):set text(weight:"bold",style:"normal")
  show heading.where(level:5):set text(weight:"bold",style:"italic")
  set footnote(numbering:"1")
  show footnote:f=>context{[#metadata(f.location())<ghsp-inline-note> (Note: #f.body)]}
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:13pt,spacing:10pt)
  set figure(gap:5pt)
  show selector(figure.where(kind:"theorem")).or(figure.where(kind:"proof"),figure.where(kind:"lemma"),figure.where(kind:"proposition"),figure.where(kind:"corollary"),figure.where(kind:"definition"),figure.where(kind:"example"),figure.where(kind:"remark")): it=>block(above:lead,below:lead,it)
  show figure.where(kind:"algorithm"): it=>{
    show line: l=>block(width:100%,above:6pt,below:6pt,l)
    block(above:lead,below:lead,it)
  }
  show raw.where(block:true):set block(above:lead,below:lead)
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
  let title()=if has(meta.title){block(width:100%,below:9pt,align(left,text(size:16pt,weight:"bold",meta.title)))}
  let field(label,v)=if has(v){block(width:100%,[#strong(label) #v])}
  let identity()=if named{
    set align(left)
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      block(width:100%,[#strong(a.name)#if has(a.at("present_address",default:"")){[; Present address: #a.present_address]}#if details.len()>0{[: #details.join("; ")]}])
      if has(a.at("note",default:"")){block(width:100%,a.note)}
    }
    let c=people.find(a=>a.at("corresponding",default:false))
    if c==none{c=people.find(a=>has(a.at("email",default:"")))}
    if c!=none{field([Corresponding author:],c.name);field([Email:],c.at("email",default:""));field([Telephone:],if has(meta.at("correspondence_phone",default:"")){meta.correspondence_phone}else{c.at("phone",default:"")})}
    field([Correspondence address:],meta.at("correspondence_address",default:""));section("Contact details","contact-details")
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:10pt,hanging-indent:24pt)}else{s("bib_manual")}
  }
  let private-front()=if named{
    section("Title note","source-note")
    section("Author note","author-note")

  }
  let key(k)=if named{k}else{k+"-blind"}
  let abs-labels=(("abstract-introduction",[Introduction]),("abstract-background",[Introduction]),("abstract-objective",[Objective]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-limitations",[Limitations]),("abstract-discussion",[Discussion]),("abstract-conclusion",[Discussion]),("abstract-conclusions",[Conclusions]))
  let abstract-block()=if present("abstract") or abs-labels.any(x=>present(x.first())){
    heading(numbering:none)[Abstract]
    if present("abstract"){s("abstract");parbreak()}
    for (k,l) in abs-labels{if present(k){block([#strong(l) #s(k)])}}
  }
  let title-statements()={
    section("Author contributions (CRediT)",key("author-contributions"));section("CRediT",key("credit"))
    if named{section("Acknowledgments","acknowledgements")}
    section("Funding",key("funding"));section("Competing interests",key("conflicts"))
    if named{section("Notes on contributors","biography")}
  }
  let declarations()={
    section("Ethics approval",key("ethics"));section("Informed consent",key("consent"));section("Consent for publication",key("consent-publication"))
    section("Trial registration",key("trial-registration"));section("Trial registry URL",key("trial-registration-url"))
    section("Data availability",key("data-availability"));section("Code availability",key("code-availability"));section("AI use declaration",key("ai-declaration"))
  }
  let key-messages()={
    heading(numbering:none)[Key Messages]
    heading(numbering:none,level:2)[Key Findings];s("key-findings");parbreak()
    heading(numbering:none,level:2)[Key Implications];s("key-implications");parbreak()
  }
  let manuscript-body()={
    set par(first-line-indent:0pt,spacing:lead)
    oni-run-in-headings(s("body"),levels:(4,5))
  }
  let title-page()={
    title();field([Short title:],meta.at("running_head",default:""));identity();private-front();title-statements();if not named{section("Title note","source-note-blind")}
  }
  let appendix()=if present("appendix"){{set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{[Appendix #numbering("A",nums.pos().first())]}else{numbering("A.1",..nums.pos())});counter(heading).update(0);set figure(numbering:n=>"A"+str(n));set math.equation(numbering:n=>"(A"+str(n)+")");counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);s("appendix")}}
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
  show footnote.entry:e=>context{if not query(<joee-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<gcan-hidden-note>).any(m=>m.value==e.note.location()) and not query(<ghsp-inline-note>).any(m=>m.value==e.note.location()){e}}
  let art(kind,legends:false,break-first:true)=context{
    let items=query(<gcan-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      if not legends and (break-first or i>0){pagebreak(weak:true)}
      let cap=if x.n!=none or x.title!=none{[#strong([#x.supplement #x.n]) #if x.title!=none{x.title}]}
      if (kind==table or (kind==image and not legends)) and cap!=none{block(width:100%,below:6pt,sticky:true,cap)}
      if kind==table{body-table(x.body)}else if not legends{align(center,x.body)}
      if kind==image and legends and cap!=none{block(width:100%,above:6pt,cap)}
      if legends or kind==table or (kind==image and not legends){if x.translated!=none{block(x.translated)};if x.note!=none{block(x.note)};x.footnotes}
    }
  }
  if mode=="title"{set page(numbering:none);title-page();return}
  if mode=="cover"{title();identity();if named{section("Cover letter","cover-letter");section("Competing interests","conflicts")};return}
  if mode in ("figures","tables"){capture({main-body();appendix()},only:true);art(if mode=="tables"{table}else{image},break-first:false);return}
  if mode=="supplement"{title();block(venue);identity();heading(numbering:none)[Supporting information];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");s("supplementary");s("supplementary-caption");references();return}
  if mode=="complete"{title-page();pagebreak(weak:true);title()}else{
    title();identity();private-front();if not named{section("Title note","source-note-blind")}
    if named and ("acknowledgements","funding","conflicts","author-contributions","credit").any(present){block([Author contributions, acknowledgments, funding and disclosure are supplied on the separate title page.])}
  }
  abstract-block();key-messages()
  if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
  if mode=="complete" or not revised{main-body()}else{capture(main-body())}
  if named and present("cover-letter"){if mode=="complete"{section("Cover letter","cover-letter")}else{block([Cover letter is supplied separately.])}}
  declarations();section("Notes","notes");references()
  if mode=="complete" or not revised{appendix()}else{capture(appendix())}
  if mode=="complete" or not revised{section("Table legends","table-legends");section("Figure captions","figure-legends")}
  else{section("Table legends","table-legends");section("Figure captions","figure-legends")}
  if mode=="complete"{if ("supplement","supplementary","supplementary-caption").any(present){pagebreak(weak:true);section("Supporting information","supplement");s("supplementary");s("supplementary-caption")}}
  else if ("supplement","supplementary","supplementary-caption").any(present){block([Supporting information is supplied separately.])}
}
