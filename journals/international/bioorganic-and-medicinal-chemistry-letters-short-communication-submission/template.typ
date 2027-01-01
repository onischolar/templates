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
  let venue="Bioorganic & Medicinal Chemistry Letters"
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:if mode=="figures"{none}else{"1"},number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:8.7pt,spacing:11.7pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:13pt,below:13pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular")
  set footnote(numbering:"1")
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:8.7pt,spacing:11.7pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top,stroke:(x:none,y:.5pt))
  show table.cell:set par(leading:8.7pt,spacing:11.7pt)
  show figure.caption:set par(leading:8.7pt,spacing:11.7pt)
  show figure.caption:set text(size:12pt)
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
  show footnote.entry:e=>context{if not query(<phil-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<anner-source-note>).any(m=>m.value==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=if has(meta.title){block(text(size:12pt,[Short Communication]));block(width:100%,below:9pt,text(size:14pt,weight:"bold",meta.title))}
  let identity()=if named{
    let units(a)=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
    let orgs=people.map(units).flatten().dedup()
    block(width:100%,people.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(v=>numbering("a",orgs.position(x=>x==v)+1)).join(","))}]).join(", "))
    for (i,u) in orgs.enumerate(){block([#super(numbering("a",i+1)) #u])}
    let corr=people.filter(a=>a.at("corresponding",default:false))
    if corr.len()==0{let e=people.filter(a=>has(a.at("email",default:"")));corr=e.slice(0,calc.min(1,e.len()))}
    for a in people{
      if corr.contains(a){block([*Corresponding author:* #a.name])}
      let d=("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if d.len()>0{block([#a.name: #d.join("; ")])}
    }
    section("Contact details","contact-details")
  }
  let references()=if present("bibliography") or present("bib_manual"){
    pagebreak(weak:true);heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:12pt,leading:8.7pt,entry-spacing:8.7pt)}else{s("bib_manual")}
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
  let capture-art(content)={
    show: if mode in ("figures","captions"){oni-figures}else{it=>it}
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{[]}else{p.footnotes}))<tox-art>])
      if mode not in ("figures","captions"){block(width:100%,above:4pt,below:4pt,[#f.supplement #n #if mode=="complete"{[appears after the figure legends.]}else{[is supplied as a separate figure file.]}])}
    }
    if mode in ("figures","captions"){
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,raw,quote,ref,math.equation,list,enum,parbreak,pagebreak):none
      show figure.where(kind:table):none
      show table:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<anner-source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let artwork(legend:false)=context{
    for (i,p) in query(<tox-art>).map(x=>x.value).enumerate(){
      if not legend{if i>0 or mode=="complete"{pagebreak(weak:true)};align(center,p.body)}
      if legend and p.title!=none{block(width:100%,above:4pt,[#strong[Figure #p.n] #p.title])}
      if has(p.translated) and legend{p.translated}
      if has(p.note) and legend{p.note}
      if has(p.footnotes) and legend{p.footnotes}
    }
  }
  let front()={
    title();identity()
    if has(meta.at("word_count",default:"")){block([Word count: #meta.word_count])}
    if named{section("Title note","source-note");section("Author note","author-note");section("Prior conference presentation","presentation-details");section("Group authorship","group-authorship")}else{section("Title note","source-note-blind")}
  }
  let abstract()={
    heading(numbering:none)[Abstract]
    s("abstract")
    if present(if named{"trial-registration"}else{"trial-registration-blind"}){s(if named{"trial-registration"}else{"trial-registration-blind"});parbreak()}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let appendix()=if present("appendix"){
    let ap=s("appendix")
    let pieces=ap.at("children",default:(ap,))
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{starts.at(i)}
      let stop=starts.at(i+1,default:pieces.len())
      counter(heading).update(0)
      counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:13pt,below:8.7pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if starts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,stop).join()
      }
    }
  }
  let body-content()={set heading(numbering:none);body-with-ai();s("figures");s("tables");appendix();if named{section("Group members","group-members")}}
  let supp-body()={
    section("Experimental evidence and methods","experimental-evidence")
    section("Compound characterization","compound-characterization")
    section("Primary data and spectra","primary-data")
    s("supplement")
  }
  let has-supp=("experimental-evidence","compound-characterization","primary-data","supplement").any(present)
  if mode=="title"{front();return}
  if mode=="figures" or mode=="captions"{capture-art(body-content());if mode=="captions"{heading(numbering:none)[Figure legends];artwork(legend:true);s("figure-legends")}else{artwork()};return}
  if mode=="cover-letter"{title();if named{identity();section("Cover letter","cover-letter")};return}
  if mode=="highlights"{section("Highlights","highlights");return}
  if mode=="graphical-abstract"{section("Graphical Abstract","graphical-abstract");return}
  if mode=="supplement"{title();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");supp-body();references();return}
  front()
  if ("abstract","trial-registration","trial-registration-blind").any(present) or meta.keywords_list.len()>0{pagebreak(weak:true);abstract()}
  capture-art(body-content())
  section("Additional notes","notes")
  section("Author Contributions",if named{"author-contributions"}else{"author-contributions-blind"})
  for (label,k) in (("Ethics approval","ethics"),("Consent to participate","consent"),("Consent to publish","consent-publication"),("Data and Code Availability Statement","data-availability"),("Funding role","funding-role"),("Declaration of generative AI and AI-assisted technologies in the manuscript preparation process","ai-writing")){
    section(label,if named{k}else{k+"-blind"})
  }
  section("Competing interests",if named{"conflicts"}else{"conflicts-blind"})
  section("Funding",if named{"funding"}else{"funding-blind"})
  if has-supp{section("Supplementary material description","supplement-caption")}
  if named{section("Acknowledgements","acknowledgements")}
  references()
  context if query(<tox-art>).len()>0 or present("figure-legends"){heading(numbering:none)[Figure legends];artwork(legend:true);s("figure-legends")}
  if mode=="complete"{artwork()};section("Table legends","table-legends")
  if mode=="complete"{
    if present("highlights"){pagebreak(weak:true);section("Highlights","highlights")}
    if present("graphical-abstract"){pagebreak(weak:true);section("Graphical Abstract","graphical-abstract")}
    if has-supp{pagebreak(weak:true);heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");supp-body()}
    if named and present("cover-letter"){pagebreak(weak:true);section("Cover letter","cover-letter")}
  }else{
    if present("graphical-abstract"){block([Graphical Abstract is supplied separately.])}
    if has-supp{block([Detailed experimental evidence and supplementary material are supplied separately.])}
    if named and present("cover-letter"){block([Cover letter is supplied separately.])}
  }
}
