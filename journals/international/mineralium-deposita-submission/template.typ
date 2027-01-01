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
  let lead=13pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false)
  set par.line(numbering:if meta.at("line_numbers",default:true) and mode in ("main","complete"){"1"}else{none},numbering-scope:"document",number-clearance:8pt)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:(x,y)=>if x==0{left+top}else{center+top})
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(leading:lead,spacing:lead)
  show table.cell:set par(leading:lead,spacing:lead)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  let body-table(body)=context{
    let start=here()
    counter("mineral-table-note").update(0)
    {
      show footnote:f=>{
        counter("mineral-table-note").step()
        context{let mark=numbering("a",counter("mineral-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<mineral-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<mineral-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<mineral-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=if has(meta.title){if mode in ("main","complete","title"){let labels=(research:"Article",brief:"Brief report",note:"Note");block(width:100%,below:4pt,text(style:"italic",labels.at(typ,default:"Article")))};block(width:100%,below:9pt,text(size:10pt,weight:"bold",meta.title))}
  let identity()=if named{
    let corresponding=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if a in corresponding or (corresponding.len()==0 and a==fallback){details.push("Corresponding author")}
      block(width:100%,[#strong(a.name)#if details.len()>0{[: #details.join("; ")]}])
    }
    section("Contact details","contact-details")
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:10pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let key(k)=if named{k}else{k+"-blind"}
  let declarations()={
    let keys=("funding","conflicts","ethics","consent","consent-publication","data-availability","materials-availability","code-availability","author-contributions")
    if named or keys.any(k=>present(key(k))){
      heading(numbering:none)[Statements and Declarations]
      for (label,k) in (("Competing interests","conflicts"),("Funding","funding"),("Ethics approval","ethics"),("Consent to participate","consent"),("Consent for publication","consent-publication"),("Data availability","data-availability"),("Materials availability","materials-availability"),("Code availability","code-availability"),("Author contributions","author-contributions")){
        if k=="conflicts" or (typ=="research" and k=="data-availability") or present(key(k)){block([*#label.* #s(key(k))]);parbreak()}
      }
    }
  }
  let abstract()={
    set par(first-line-indent:0pt)
    let parts=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if parts.any(present){block([*Abstract:* #parts.filter(present).map(s).join([ ])])}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])}
  }
  let title-page()={
    set par(first-line-indent:0pt)
    title();identity();let k=key("source-note")
    if present(k){footnote(numbering:n=>"")[#s(k)]}
    if named{section("Acknowledgments","acknowledgements");section("Author note","author-note")}
    abstract()
  }
  let cover()=if named{heading(numbering:none)[Cover letter];s("cover-letter")}
  if mode=="cover"{title-page();cover();return}
  if mode=="title"{title-page();return}
  let supplement()={heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);s("supplement");section("Supplementary material captions","supplementary-caption")}
  if mode=="supplement"{title();block([Mineralium Deposita]);identity();supplement();references();return}
  let source()={
  oni-run-in-headings({
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let tail()={
      for (label,k) in (("AI use declaration","ai-declaration"),){
        let field=key(k)
        if present(field){heading(level:2,numbering:none,label);s(field);parbreak()}
      }
    }
    for (i,x) in items.enumerate(){if stop!=none and i==stop{tail()};x}
    if stop==none{tail()}
  },levels:(4,5))
  s("figures");s("tables")
  }
  let appendix()=if present("appendix") {{
    set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0)
    show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]))
    s("appendix")
  }}
  let capture(body,source-only:false)={
    show figure:f=>context{
      if f.kind==image or f.kind==table{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:title,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement))<mineral-art>])
        if not source-only{block(width:100%,above:5pt,below:5pt,[#strong[#f.supplement #n] is supplied separately.])}
      }else if not source-only{f}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<mineral-art>]);if not source-only{block([Table is supplied separately.])}}
    if source-only{
      set heading(outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:none;show footnote.entry:none
      pdf.artifact(body)
    }else{body}
  }
  let independent-table(body)=context{
    let start=here()
    counter("mineral-independent-note").update(0)
    context{for m in query(<mineral-independent-note>).filter(m=>m.value.start==start){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}}
    {
      show footnote:f=>{
        counter("mineral-independent-note").step()
        context{let mark=numbering("a",counter("mineral-independent-note").get().first());[#super(mark)#metadata((start:start,mark:mark,body:f.body))<mineral-independent-note>]}
      }
      body
    }
  }
  let figure-captions()=context{
    let entries=query(<mineral-art>).map(m=>m.value).filter(r=>r.kind==image)
    if entries.len()>0 or present("figure-legends"){
      pagebreak(weak:true);heading(numbering:none)[Figure captions]
      for r in entries{
        if r.n!=none{block(width:100%,sticky:true,[#strong[#r.supplement #r.n.] #if r.title!=none{r.title}])}
        if r.translated!=none{block(r.translated)}
      }
      s("figure-legends")
    }
  }
  let deferred(kind,full-caption:true)=context{
    let entries=query(<mineral-art>).map(m=>m.value).filter(r=>r.kind==kind)
    for (i,r) in entries.enumerate(){
      if i>0 and mode in ("figures","tables"){pagebreak(weak:true)}
      let cap=if r.n!=none{block(width:100%,sticky:true,[#strong[#r.supplement #r.n.] #if r.title!=none and (full-caption or kind==table){r.title}])}
      if kind==table{cap;body-table(r.body)}else{cap;r.body}
      if r.translated!=none and (full-caption or kind==table){block(r.translated)}
      if r.note!=none{block(r.note)}
      r.footnotes
    }
  }
  if mode in ("figures","tables"){set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt);show footnote.entry:none;capture({source();appendix()},source-only:true);deferred(if mode=="tables"{table}else{image},full-caption:mode=="tables");if mode=="tables"{section("Table legends","table-legends")};return}
  title-page()
  counter(footnote).update(0)
  if mode=="complete"{source();appendix()}else{capture({source();appendix()})}
  section("Additional notes","notes")
  if present("body") or present("abstract"){declarations()}
  references()
  if mode=="main"{figure-captions()}else{section("Additional figure legends","figure-legends")}
  if mode=="complete"{section("Table legends","table-legends")}else if present("table-legends"){block([Table legends accompany the separately supplied tables.])};if mode!="complete"{section("Supplementary material captions","supplementary-caption")}
  if named and present("cover-letter"){if mode=="complete"{cover()}else{block([The cover letter accompanies the submission separately.])}}
  if ("supplement","supplementary-caption").any(present){if mode=="complete"{supplement()}else{if present("supplement"){block([Supplementary material is supplied separately.])}}}
}
