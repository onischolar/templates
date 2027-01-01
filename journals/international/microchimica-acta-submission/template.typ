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
  let typ=meta.at("article_type",default:"research")
  let key(k)=if named{k}else{k+"-blind"}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:3.8pt,spacing:6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:11pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set footnote(numbering:"1")
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:3pt,spacing:4pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
  show figure.caption:set text(size:10pt)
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
  let title()=if has(meta.title){block(width:100%,below:9pt,text(size:14pt,weight:"bold",meta.title))}
  let identity()=if named{
    let chosen=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if a.at("corresponding",default:false) or (chosen.len()==0 and a==fallback){details.push("Corresponding author")}
      block(width:100%,[#strong(a.name)#if details.len()>0{[: #details.join("; ")]}])
    }
    section("Contact details","contact-details")
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:10pt,leading:3.8pt,entry-spacing:6pt)}else{s("bib_manual")}
  }
  let declarations()=if present("body") or present("abstract"){
    heading(numbering:none)[Statements and Declarations]
    for (label,k) in (("Funding","funding"),("Competing interests","conflicts"),("Author contributions","author-contributions"),("Data availability","data-availability"),("Materials availability","materials-availability"),("Code availability","code-availability"),("Ethics approval","ethics"),("Consent","consent")){
      if k=="conflicts" or (k=="data-availability" and typ!="review"){
        heading(level:2,numbering:none,label);s(key(k));parbreak()
      }else{section(label,key(k))}
    }
  }
  let front()={
    title();identity()
    section("Title note",key("source-note"))
    if named{section("Acknowledgments","acknowledgements");section("Author note","author-note")}
  }
  let abstract-part()={
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])}
  }
  let supplement()={
    heading(numbering:none)[Supplementary material]
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    s("supplement");section("Supplementary material captions","supplementary-caption")
  }
  let ga()={heading(numbering:none)[Graphical abstract];s("graphical-abstract")}
  if mode=="title"{front();abstract-part();return}
  if mode=="graphical"{ga();return}
  if mode=="supplement"{title();block([Microchimica Acta]);identity();supplement();references();return}
  front();abstract-part()
  let body=s("body")
  let items=if has(body){body.at("children",default:(body,))}else{()}
  let method-labels=([Experimental],[Methods],[Method],[Materials and Methods],[Materials and methods],[EXPERIMENTAL],[METHODS])
  let res-labels=([Results],[Results and Discussion],[Results and discussion],[RESULTS],[RESULTS AND DISCUSSION])
  let dis-labels=([Discussion],[DISCUSSION])
  let con-labels=([Conclusion],[Conclusions],[CONCLUSION],[CONCLUSIONS])
  let intro-labels=([Introduction],[INTRODUCTION])
  let top(x)=x.func()==heading and x.at("depth",default:1)==1
  let mi=items.position(x=>top(x) and x.body in method-labels)
  let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>top(items.at(i)))}
  let ri=items.position(x=>top(x) and x.body in res-labels)
  let di=if ri==none{none}else{range(ri+1,items.len()).find(i=>top(items.at(i)) and items.at(i).body in dis-labels)}
  let dend=if di==none{none}else{range(di+1,items.len()).find(i=>top(items.at(i)))}
  let ai()=if present(key("ai-declaration")){heading(level:2,numbering:none)[AI use declaration];s(key("ai-declaration"));parbreak()}
  oni-run-in-headings({
  for (i,x) in items.enumerate(){
    if stop!=none and i==stop{ai()}
    if typ!="review" and top(x){
      let h=if x.body in method-labels{[Experimental]}else if x.body in res-labels{[Results and Discussion]}else if x.body in dis-labels and ri==none{[Results and Discussion]}else if x.body in con-labels{[Conclusions]}else if x.body in intro-labels{[Introduction]}else{x.body}
      let lev=if x.body in dis-labels and ri!=none and i > ri{2}else{1}
      if h!=x.body or lev!=1{
        let lab=x.at("label",default:none)
        if lab!=none{[#heading(depth:lev,numbering:none,h)#lab]}else{heading(depth:lev,numbering:none,h)}
      }else{x}
    }else if typ!="review" and di!=none and i > di and (dend==none or i < dend) and x.func()==heading{
      let lab=x.at("label",default:none)
      if lab!=none{[#heading(depth:x.at("depth",default:2)+1,numbering:none,x.body)#lab]}else{heading(depth:x.at("depth",default:2)+1,numbering:none,x.body)}
    }else{x}
  }
  },levels:(4,5))
  if stop==none{ai()}
  s("figures");s("tables")
  if present("appendix"){{set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0);s("appendix")}}
  section("Additional notes","notes")
  section("Graphical abstract AI disclosure",key("graphical-abstract-ai"))
  declarations();references()
  section("Additional figure legends","figure-legends");section("Table legends","table-legends")
  if mode!="complete" or not present("supplement"){section("Supplementary material captions","supplementary-caption")}
  if present("graphical-abstract"){
    if mode=="complete"{ga()}else{block([The graphical abstract is supplied as a separate original graphic.])}
  }
  if present("supplement"){
    if mode=="complete"{supplement()}else{block([Supplementary material is supplied separately.])}
  }
}
