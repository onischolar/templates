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
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false)
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if meta.at("line_numbers",default:true) and mode in ("main","complete")
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set footnote(numbering:"1")
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:15.6pt,spacing:15.6pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(inset:4pt,align:left+top)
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
    let units(a)=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
    let all=people.map(units).flatten().dedup()
    let marked=people.filter(a=>a.at("corresponding",default:false))
    let fallback=people.find(a=>has(a.at("email",default:"")))
    let corr(a)=a in marked or (marked.len()==0 and a==fallback)
    if people.len()>0{block(width:100%,people.map(a=>{
      let sign=units(a).map(u=>str(all.position(x=>x==u)+1)).join(",")+(if corr(a){"*"}else{""})
      [#a.name#if sign!=""{super(sign)}]
    }).join([, ],last:[ and ]))}
    for (i,u) in all.enumerate(){block([#super(str(i+1)) #u])}
    for a in people{
      let detail=("department","location","address","email","orcid").map(k=>a.at(k,default:"")).filter(has)
      if detail.len()>0{block([#if corr(a){[Corresponding author: ]}#a.name: #detail.join("; ")])}
    }
    section("Contact details","contact-details")
  }
  let references()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:15.6pt)}else{s("bib_manual")}
  }
  let get(k,d:false)=meta.at(k,default:d)
  let stmt(label,k,flag,none-text:[Not applicable],level:2)={
    heading(level:level,numbering:none,label)
    if present(key(k)){s(key(k))}else if get(flag){none-text}
    parbreak()
  }
  let declarations()=if present("body") or present("abstract"){
    heading(numbering:none)[Acknowledgements]
    if named and present("acknowledgements"){s("acknowledgements")}else if named and get("no_ack"){[Not applicable]}
    parbreak()
    heading(numbering:none)[Author Contributions];s(key("author-contributions"));parbreak()
    stmt("Data Availability","data-availability","na_data",level:1)
    section("Materials availability",key("materials-availability"))
    section("Code availability",key("code-availability"))
    section("Source note",key("source-note"))
    heading(numbering:none)[Declarations]
    stmt("Ethics approval and consent to participate","ethics","na_ethics")
    stmt("Consent for publication","consent","na_consent")
    stmt("Competing interests","conflicts","no_conflict",none-text:[The authors declare no competing interests.])
    stmt("Funding","funding","no_funding",none-text:[The authors received no funding.])
    section("Author information",key("author-note"))
  }
  let abs()={
    let parts=("abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if present("abstract") or parts.any(present){
      if typ=="book" and mode!="complete"{block([The book review does not require an abstract. It remains in the complete preview.])}
      else{
        heading(numbering:none)[Abstract]
        s("abstract")
        if parts.any(present){
          block([*Background* #s("abstract-background") #s("abstract-objective") #s("abstract-methods")])
          block([*Results* #s("abstract-results")])
          block([*Conclusions* #s("abstract-conclusions")])
        }
      }
    }
    if meta.keywords_list.len()>0{block([*Keywords* #meta.keywords_list.sorted(key:w=>lower(w)).join(", ")])}
  }
  let cover()=if named{
    title();block([Article type: #typ])
    section("Cover letter","cover-letter")
    section("Special collection","special-collection")
    section("Editor approval","editor-approval")
    section("Previous submissions","prior-submissions")
    section("Recommended reviewers","recommended-reviewers")
    section("Opposed reviewers","opposed-reviewers")
  }
  let supplement()={
    heading(numbering:none)[Supplementary information]
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    s("supplement");section("Supplementary material captions","supplementary-caption")
  }
  let only-art(input)={
    if not has(input){return}
    for x in input.at("children",default:(input,)){
      let child=x.at("child",default:none)
      if x.func() in (figure,table,(context none).func()) or (child!=none and child.func()==(context none).func()){x}
    }
  }
  let art-source()={for k in ("body","figures","tables"){only-art(s(k))}}
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body,source-only:false)={
    show figure:f=>context{
      if f.kind==image or f.kind==table{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        let original=if p==none{f.body}else{p.body};let alts=graphic-alt(original).filter(has);let alt=if alts.len()>0{alts.join("; ")}else{f.at("alt",default:none)}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:title,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:alt))<fire-art>])
        if not source-only{block(width:100%,[#f.supplement #if n!=none{n} is placed after the text.])}
      }else if not source-only{f}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<fire-art>]);if not source-only{block([Table is placed after the text.])}}
    if source-only{
      set heading(outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:none
      show footnote.entry:none
      pdf.artifact(body)
    }else{body}
  }
  let art(kind)=context{
    for (i,r) in query(<fire-art>).map(m=>m.value).filter(r=>r.kind==kind).enumerate(){
      if i>0{pagebreak(weak:true)}
      if r.n!=none{block(width:100%,sticky:true,[#strong([#r.supplement #r.n.]) #if r.title!=none and (kind==table or mode=="figures"){r.title}])}
      if r.kind==table{body-table(r.body)}else{r.body}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      {show footnote:f=>f.body;r.footnotes}
    }
  }
  if mode=="cover"{cover();return}
  if mode=="title"{title();identity();section("Book details","book-details");abs();return}
  if mode=="supplement"{title();block([Fire Ecology]);identity();supplement();references();return}
  if mode=="figures"{
    {show footnote.entry:none;capture({art-source();only-art(s("appendix"))},source-only:true)}
    art(image)
    section("Additional figure legends","figure-legends");return
  }
  title();identity();section("Book details","book-details");abs()
  let body=s("body")
  let items=if has(body){body.at("children",default:(body,))}else{()}
  let top(x)=x.func()==heading and x.at("depth",default:1)==1
  let mi=items.position(x=>top(x) and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
  let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>top(items.at(i)))}
  let ai()=if present(key("ai-declaration")){heading(level:2,numbering:none)[AI use declaration];s(key("ai-declaration"));parbreak()}
  for (i,x) in items.enumerate(){
    if stop!=none and i==stop{ai()}
    if typ in ("research","brief","case","conference") and top(x) and x.body in ([Introduction],[INTRODUCTION],[Conclusion],[CONCLUSION]){
      let h=if x.body in ([Introduction],[INTRODUCTION]){[Background]}else{[Conclusions]}
      let lab=x.at("label",default:none)
      if lab!=none{[#heading(numbering:none,h)#lab]}else{heading(numbering:none,h)}
    }else{x}
  }
  if stop==none{ai()}
  s("figures");s("tables")
  if present("appendix"){{set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0);s("appendix")}}
  section("Abbreviations","abbreviations")
  section("Additional notes","notes")
  declarations();references()
  section("Additional figure legends","figure-legends");section("Table legends","table-legends")
  
  if named and ("cover-letter","recommended-reviewers","opposed-reviewers","prior-submissions","special-collection","editor-approval").any(present){
    if mode=="complete"{cover()}else{block([The cover letter and reviewer information accompany submission separately.])}
  }
  if present("supplement") or present("supplementary-caption"){
    if mode=="complete"{supplement()}else{block([Supplementary information is supplied separately.])}
  }
}
