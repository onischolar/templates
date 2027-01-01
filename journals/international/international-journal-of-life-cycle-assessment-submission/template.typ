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
  let lead=7.25pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1):set text(size:10pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(alt:"Table follows the references.") if mode=="main"
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(leading:lead,spacing:lead)
  show table.cell:set par(leading:lead,spacing:lead)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(left,it))
  let body-table(body)=context{
    let start=here()
    counter("lca-table-note").update(0)
    {
      show footnote:f=>{
        counter("lca-table-note").step()
        context{let mark=numbering("a",counter("lca-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<lca-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<lca-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<lca-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=if has(meta.title){if mode in ("main","complete","title"){let labels=(research:"Original Research",review:"Review Article",discussion:"Commentary / Discussion",editorial:"Editorial",letter:"Letter to the Editor",book:"Book Review",conference:"Conference Report");block(width:100%,below:4pt,text(style:"italic",labels.at(meta.at("article_type",default:"research"),default:"Research Article")))};block(width:100%,below:9pt,text(size:10pt,weight:"bold",meta.title))}
  let identity()=if named{
    let corresponding=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if a in corresponding or (corresponding.len()==0 and a==fallback){details.push("Corresponding author")}
      block(width:100%,[#strong(a.name)#if details.len()>0{[: #details.join("; ")]}])
    }
    for (label,k) in (("Telephone","correspondence_phone"),("Fax","correspondence_fax")){let v=meta.at(k,default:"");if has(v){block([#label: #v])}}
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
      for (label,k) in (("Funding","funding"),("Competing interests","conflicts"),("Ethics approval","ethics"),("Consent to participate","consent"),("Consent for publication","consent-publication"),("Data availability","data-availability"),("Materials availability","materials-availability"),("Code availability","code-availability"),("Author contributions","author-contributions")){
        if k in ("funding","conflicts") or (k=="data-availability" and typ=="research"){heading(numbering:none,label);s(key(k));parbreak()}else{section(label,key(k))}
      }
    }
  }
  let abstract()={
    let parts=(("Purpose","abstract-objective"),("Methods","abstract-methods"),("Results and discussion","abstract-results"),("Conclusions","abstract-conclusions"),("Recommendations","abstract-recommendations"))
    if present("abstract") or parts.any(x=>present(x.last())) or (typ=="research" and mode in ("main","complete")){heading(numbering:none)[Abstract];if present("abstract"){s("abstract");parbreak()};for (t,k) in parts{if present(k) or (typ=="research" and k!="abstract-recommendations"){block([*#t:* #s(k)])}}}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let title-page()={
    title();identity();let k=key("source-note")
    if present(k){footnote(numbering:n=>"")[#s(k)]}
    if named{section("Author note","author-note")}
  }
  let cover()=if named{heading(numbering:none)[Cover letter];s("cover-letter");section("Suggested reviewers (at least two, preferably three)","reviewer-suggestions")}
  if mode=="cover"{title-page();cover();return}
  if mode=="title"{title-page();abstract();return}
  let supplement()={heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);s("supplement");section("Supplementary material captions","supplementary-caption")}
  if mode=="supplement"{title();block([International Journal of Life Cycle Assessment]);identity();supplement();references();return}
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
  if present("appendix"){{
    set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0)
    show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]))
    s("appendix")
  }}
  }
  let capture(body,source-only:false)={
    show figure:f=>context{
      if f.kind==image or f.kind==table{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:title,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement))<lca-art>])
        if not source-only{block(width:100%,above:5pt,below:5pt,[#strong[#f.supplement #n] appears after the reference list.])}
      }else if not source-only{f}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<lca-art>]);if not source-only{block([Table appears after the reference list.])}}
    if source-only{
      set heading(outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:none;show footnote.entry:none
      pdf.artifact(body)
    }else{body}
  }
  let independent-table(body)=context{
    let start=here()
    counter("lca-independent-note").update(0)
    {
      show footnote:f=>{
        counter("lca-independent-note").step()
        context{let mark=numbering("a",counter("lca-independent-note").get().first());[#super(mark)#metadata((mark:mark,body:f.body))<lca-independent-note>]}
      }
      body
    }
    context{
      for m in query(selector(<lca-independent-note>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
    }
  }
  let figure-captions()=context{
    let entries=query(<lca-art>).map(m=>m.value).filter(r=>r.kind==image)
    if entries.len()>0 or present("figure-legends"){
      heading(numbering:none)[Figure captions]
      for r in entries{
        if r.n!=none{block(width:100%,sticky:true,[#strong[#r.supplement #r.n] #if r.title!=none{r.title}])}
        if r.translated!=none{block(r.translated)}
      }
      s("figure-legends")
    }
  }
  let deferred(kind,full-caption:true)=context{
    let entries=query(<lca-art>).map(m=>m.value).filter(r=>r.kind==kind)
    for (i,r) in entries.enumerate(){
      if i>0 and mode in ("figures","tables"){pagebreak(weak:true)}
      let cap=if r.n!=none{block(width:100%,sticky:true,[#strong[#r.supplement #r.n] #if r.title!=none and (full-caption or kind==table){r.title}])}
      if kind==table{cap;if mode=="main"{body-table(r.body)}else{independent-table(r.body)}}else{cap;r.body}
      if r.translated!=none and (full-caption or kind==table){block(r.translated)}
      if r.note!=none{block(r.note)}
      r.footnotes
    }
  }
  if mode in ("figures","tables"){set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt);show footnote.entry:none;capture(source(),source-only:true);deferred(if mode=="tables"{table}else{image});return}
  title-page();abstract()
  counter(footnote).update(0)
  if mode=="complete"{source()}else{capture(source())}
  section("Recommendations","recommendations");section("Additional notes","notes")
  if named{section("Acknowledgments","acknowledgements")}
  if present("body") or present("abstract"){declarations()}
  references()
  if mode=="main"{deferred(table);figure-captions();deferred(image,full-caption:false)}else{section("Additional figure legends","figure-legends")}
  section("Table legends","table-legends");if mode!="complete"{section("Supplementary material captions","supplementary-caption")}
  if named and ("cover-letter","reviewer-suggestions").any(present){if mode=="complete"{cover()}else{block([The cover letter accompanies the submission separately.])}}
  if ("supplement","supplementary-caption").any(present){if mode=="complete"{supplement()}else{if present("supplement"){block([Supplementary material is supplied separately.])}}}
}
