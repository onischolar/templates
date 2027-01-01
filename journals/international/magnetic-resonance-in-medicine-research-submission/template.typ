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
  let venue="Magnetic Resonance in Medicine"
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:8pt,spacing:6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(width:100%,above:13pt,below:13pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular")
  set footnote(numbering:"1")
  show footnote.entry:set text(size:11pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:8pt,spacing:6pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
  show table.cell:set par(leading:8pt,spacing:6pt)
  show figure.caption:set par(leading:8pt,spacing:6pt)
  show figure.caption:set text(size:11pt)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  let body-table(body)=context{
    let start=here()
    counter("phil-table-note").update(0)
    {
      show footnote:f=>{
        counter("phil-table-note").step()
        context{let mark=numbering("a",counter("phil-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<phil-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<phil-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<phil-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=if has(meta.title){block(text(size:11pt,[Research Article]));block(width:100%,below:9pt,text(size:14pt,weight:"bold",meta.title))}
  let identity()=if named{
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if a.at("corresponding",default:false){details.push("Corresponding author")}
      block(width:100%,[#strong(a.name)#if details.len()>0{[: #details.join("; ")]}])
    }
    section("Contact details","contact-details")
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:11pt,leading:8pt,entry-spacing:6pt)}else{s("bib_manual")}
  }
  let ai-label(x)={
    if x.func()==text{x.text}else if x.has("children"){x.children.map(ai-label).join("")}else if x.has("body"){ai-label(x.body)}else{""}
  }
  let body-with-ai()={
    let body=s("body")
    let key=if named{"ai-declaration"}else{"ai-declaration-blind"}
    if not has(s(key)){body;return}
    let items=if has(body){body.at("children",default:(body,))}else{()}
    let hi=items.position(x=>x.func()==heading and ai-label(x.body).match(regex("(?i)\\b(methods?|methodology)\\b"))!=none)
    if hi==none{body;heading(numbering:none)[AI use declaration];s(key);parbreak()}
    else{
      let depth=items.at(hi).at("depth",default:1)
      let stop=range(hi+1,items.len()).find(k=>items.at(k).func()==heading and items.at(k).at("depth",default:1)<=depth)
      if stop==none{stop=items.len()}
      items.slice(0,stop).join()
      heading(level:depth+1)[AI use declaration];s(key);parbreak()
      items.slice(stop).join()
    }
  }
  let defer-tables(content)={
    show figure.where(kind:table):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      pdf.artifact([#metadata((n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes))<tox-table>])
      block(width:100%,above:4pt,below:4pt,[#f.supplement #if n!=none{n} appears at the end of the manuscript.])
    }
    show table:t=>pdf.artifact([#metadata((n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<tox-table> Table appears at the end of the manuscript.])
    content
  }
  let replay-tables()=context{
    for (i,p) in query(<tox-table>).map(m=>m.value).enumerate(){
      pagebreak(weak:true)
      if p.n!=none or p.title!=none{block(width:100%,sticky:true,[#strong[#p.supplement #p.n] #p.title])}
      body-table(p.body)
      if p.translated!=none{block(p.translated)}
      if p.note!=none{block(p.note)}
      p.footnotes
    }
  }
  let capture-art(content)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{[]}else{p.footnotes}))<tox-art>])
      f
    }
    content
  }
  let artwork(legend:false)=context{
    for p in query(<tox-art>).map(x=>x.value){
      if not legend{pagebreak(weak:true);align(center,p.body)}
      if legend and p.title!=none{block(width:100%,above:4pt,[#strong[Figure #p.n] #p.title])}
      if has(p.translated) and legend{p.translated}
      if has(p.note) and legend{p.note}
      if has(p.footnotes) and legend{p.footnotes}
    }
  }
  let body-notes(content)={
    show footnote:f=>{
      counter("mrm-body-note").step()
      context{let mark=counter("mrm-body-note").get().first();[#super(str(mark))#metadata((loc:f.location(),mark:mark,body:f.body))<mrm-body-note>]}
    }
    content
  }
  show footnote.entry:e=>context if not query(<mrm-body-note>).any(x=>x.value.loc==e.note.location()) and not query(<phil-table-note>).any(x=>x.value.loc==e.note.location()){e}
  let endnotes()=context if query(<mrm-body-note>).len()>0{
    pagebreak(weak:true)
    heading(numbering:none)[Footnotes]
    set par(leading:14.3pt,spacing:8pt)
    for x in query(<mrm-body-note>){block(width:100%,[#super(str(x.value.mark)) #x.value.body])}
  }
  let abstract()={
    section("Abstract","abstract")
    for (k,label) in (("abstract-purpose","Purpose:"),("abstract-methods","Methods:"),("abstract-theory-methods","Theory and Methods:"),("abstract-results","Results:"),("abstract-conclusions","Conclusion:")){
      if present(k){block([*#label* #s(k)])}
    }
    if present("trial-registration"){s("trial-registration");parbreak()}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let front()={title();identity();if has(meta.at("word_count",default:"")){block([Word count: #meta.word_count])};if named{section("Title note","source-note");section("Author note","author-note")}}
  if mode=="title"{front();return}
  if mode=="cover-letter"{title();if named{identity();section("Cover letter","cover-letter")};return}
  if mode=="supplement"{title();heading(numbering:none)[Supporting Information];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");s("supporting-information");section("Supporting information captions","supporting-captions");references();return}
  title();identity()
  if has(meta.at("word_count",default:"")){block([Word count: #meta.word_count])}
  if named{section("Title note","source-note");section("Author note","author-note")}
  if ("abstract","abstract-purpose","abstract-methods","abstract-theory-methods","abstract-results","abstract-conclusions").any(present) or meta.keywords_list.len()>0{
    pagebreak(weak:true)
    abstract()
  }
  if present("body"){pagebreak(weak:true)}
  set par.line(numbering:"1",numbering-scope:"document",number-clearance:8pt) if meta.at("line_numbers",default:true)
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  capture-art(defer-tables(body-notes({body-with-ai();s("figures");s("tables")
    if present("appendix"){{set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0);s("appendix")}}
  })))
  section("Additional notes","notes")
  if named{section("Acknowledgments","acknowledgements");section("Funding","funding");section("Author Contributions","author-contributions")}
  for (label,k) in (("Competing Interests","conflicts"),("Ethics approval","ethics"),("Consent","consent"),("Consent to publish","consent-publication"),("Data Availability Statement","data-availability")){section(label,if named{k}else{k+"-blind"})}
  set par.line(numbering:none)
  references();replay-tables();endnotes()
  context if query(<tox-art>).len()>0 or present("figure-legends"){pagebreak(weak:true);heading(numbering:none)[Figure legends];artwork(legend:true);s("figure-legends")}
  section("Table legends","table-legends")
  section("Supporting Information captions","supporting-captions")
  let supp=present("supplement") or present("supporting-information")
  if mode=="complete"{
    if supp{pagebreak(weak:true);section("Supporting Information","supplement");s("supporting-information")}
    if named and present("cover-letter"){pagebreak(weak:true);section("Cover letter","cover-letter")}
  }else{
    if supp{block([Supporting information is supplied separately.])}
    if named and present("cover-letter"){block([Cover letter is supplied separately.])}
  }
}
