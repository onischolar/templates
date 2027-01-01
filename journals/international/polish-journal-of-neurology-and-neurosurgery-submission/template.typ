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
  let short=meta.at("article_type",default:"research")=="short"
  let limit=if short{1}else{2}
  let venue="Polish Journal of Neurology and Neurosurgery"
    set document(title:meta.title,author:people.map(a=>a.name))
  let lead=15.6pt
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right) if meta.at("line_numbers",default:false) and mode in ("main","complete")
  show table:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show raw:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:11pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:4):set text(weight:"bold",style:"normal")
  show heading.where(level:5):set text(weight:"bold",style:"italic")
  set footnote(numbering:"1")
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
    counter("pjnns-table-note").update(0)
    {
      show footnote:f=>{
        counter("pjnns-table-note").step()
        context{let mark=numbering("a",counter("pjnns-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<pjnns-table-note>]}
      }
      body
    }
    context{for m in query(selector(<pjnns-table-note>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}}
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
    let units(a)=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
    let all=people.map(units).flatten().dedup()
    let marked=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    let corr(a)=a in marked or (marked.len()==0 and a==fallback)
    if people.len()>0{
      block(width:100%,people.map(a=>{
        let aff=units(a).map(v=>numbering("a",all.position(x=>x==v)+1)).join(",")
        [#strong(a.name)#if has(a.at("degree",default:"")){[ #a.degree]}#if aff!=""{super(aff)}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}#if corr(a){super("*")}]
      }).join([, ]))
    }
    for (i,u) in all.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #u])}
    for a in people{
      let details=("position","department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if details.len()>0{block([#a.name: #details.join("; ")])}
      if has(a.at("note",default:"")){block(a.note)}
      if corr(a){field([Corresponding author:],a.name)}
    }
    field([Correspondence address:],meta.at("correspondence_address",default:""))
    field([Correspondence telephone:],meta.at("correspondence_phone",default:""))
    section("Contact details","contact-details")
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
  let abs-labels=(("abstract-objective",[Aim of the study]),("abstract-rationale",[Clinical rationale for the study]),("abstract-methods",[Materials and Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions and Clinical Implications]))
  let abstract-block()=if present("abstract") or abs-labels.any(x=>present(x.first())){
    heading(numbering:none)[Abstract]
    if present("abstract"){s("abstract");parbreak()}
    for (k,l) in abs-labels{if present(k) and (k!="abstract-rationale" or not short or mode=="complete"){block([#strong(l): #s(k)])}}
  }
  let title-page()={
    title();identity();private-front()
    if named{section("Acknowledgments","acknowledgements")}
    section("Conflicts of interest",key("conflicts"))
  }
  let portal(complete:false)={
    heading(numbering:none)[Article Information and Declarations]
    for (lab,k) in (("Data availability statement","data-availability"),("Role of artificial intelligence in creating content","ai-declaration"),("Ethics statement","ethics"),("Authors’ contribution","author-contributions"),("CRediT","credit"),("Funding","funding"),("Acknowledgments","acknowledgements"),("Conflict of interest","conflicts"),("Supplementary materials","supplementary-caption")){
      let field=if k in ("acknowledgements","supplementary-caption"){k}else{key(k)}
      if (k!="acknowledgements" or named) and (not complete or k not in ("ethics","funding","acknowledgements","conflicts","supplementary-caption")){heading(level:2,numbering:none,lab);s(field);parbreak()}
    }
    if named{section("Author statement","author-statement")}
  }
  let declarations()={section("Funding",key("funding"));section("Conflicts of interest",key("conflicts"))}
  let manuscript-body()={
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Materials and Methods],[Materials and methods],[Methods],[Method],[METHODS]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let ethics()=if present(key("ethics")){heading(level:if mi==none{1}else{2},numbering:none)[Ethics statement];s(key("ethics"));parbreak()}
    for (i,x) in items.enumerate(){if stop!=none and i==stop{ethics()};x}
    if stop==none{ethics()}
  }
  let appendix()=if present("appendix"){{set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{[Appendix #numbering("A",nums.pos().first())]}else{numbering("A.1",..nums.pos())});counter(heading).update(0);set figure(numbering:n=>"A"+str(n));set math.equation(numbering:n=>"(A"+str(n)+")");counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);s("appendix")}}
  let main-body()={manuscript-body();s("figures");s("tables")}
  let capture(content,only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        let index=query(selector(<pjnns-art>).before(here())).filter(m=>m.value.kind==f.kind).len()+1
        pdf.artifact([#metadata((kind:f.kind,n:n,index:index,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<pjnns-art>])
        if not only{
          if index>limit{block(width:100%,[#f.supplement #n is supplied in the supplementary material.])}
          else if f.kind==image{block(width:100%,[#strong([#f.supplement #n.]) #p.title]);if p.translated!=none{block(p.translated)};if p.note!=none{block(p.note)};p.footnotes}
          else{block(width:100%,[#f.supplement #n is placed at the end of the manuscript.])}
        }
      }
    }
    show table:t=>context{
      let index=query(selector(<pjnns-art>).before(here())).filter(m=>m.value.kind==table).len()+1
      pdf.artifact([#metadata((kind:table,n:none,index:index,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<pjnns-art>])
      if not only{if index>limit{[This table is supplied in the supplementary material.]}else{[This table is placed at the end of the manuscript.]};parbreak()}
    }
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<pjnns-hidden-note>])}
      show heading:set heading(bookmarked:false,outlined:false)
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context{if not query(<pjnns-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<pjnns-hidden-note>).any(m=>m.value==e.note.location()){e}}
  let art(kind,legends:false,break-first:true,excess:false)=context{
    let items=query(<pjnns-art>).map(m=>m.value).filter(x=>x.kind==kind and (if excess{x.index>limit}else{x.index<=limit}))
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
  if mode=="cover"{title();identity();if named{section("Cover letter","cover-letter");section("Author statement","author-statement")};return}
  if mode=="declarations"{title();identity();portal();return}
  if mode in ("figures","tables"){capture({main-body();appendix()},only:true);art(if mode=="tables"{table}else{image},break-first:false);return}
  if mode=="supplement"{
    capture({main-body();appendix()},only:true)
    title();block(venue);identity();heading(numbering:none)[Supplementary material]
    art(table,excess:true);art(image,excess:true)
    s("supplement");s("supplementary-caption");references();return
  }
  title-page()
  abstract-block()
  if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
  if short and mode!="complete" and present("abstract-rationale"){block([The clinical rationale is excluded from the Short communication abstract and retained in the complete copy.])}
  if mode=="complete"{main-body();appendix()}else{capture({main-body();appendix()})}
  declarations();section("Notes","notes");references()
  if mode!="complete"{art(table);section("Table legends","table-legends");section("Figure captions","figure-legends")}
  else{section("Table legends","table-legends");section("Figure captions","figure-legends");portal(complete:true);if named{section("Cover letter","cover-letter")};section("Supplementary material","supplement");s("supplementary-caption")}
  if mode!="complete" and ("data-availability","ai-declaration","author-contributions","credit").any(k=>present(key(k))){block([Additional declarations accompany the submission separately.])}
  if mode!="complete" and ("supplement","supplementary-caption").any(present){block([Supplementary material is supplied separately.])}
  if mode!="complete" and named and ("cover-letter","author-statement").any(present){block([Cover letter and author statement accompany the submission separately.])}
}
