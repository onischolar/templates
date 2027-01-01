#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  let lead=13pt
  let corr=authors.find(a=>a.at("corresponding",default:false))
  if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
  set page(paper:"a4",margin:2.54cm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set par.line(numbering:"1",numbering-scope:"document") if g("line_numbers",d:true) and mode in ("main","complete")
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show footnote:f=>[ (#f.body)]
  show footnote.entry:none
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"regular")
  show heading:set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1):h=>block(width:100%,sticky:true,above:lead+8pt,below:lead,strong(h.body))
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>[#emph(it.body). ]
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.caption:c=>block(width:100%,sticky:true,align(left,[
    #if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);[ ]}
    #c.body
  ]))
  set table(align:left+top,inset:(x:4pt,y:4pt),stroke:(x:none,y:.5pt))
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show footnote.entry:e=>context{if not query(<bspi-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("bspi-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<bspi-table-note>#super(mark)]
        }
      }
      body
    }
    context{
      let entries=query(<bspi-table-note>).map(m=>m.value).filter(e=>e.owner==owner)
      for e in entries{block(width:100%,above:3pt,[#super(e.mark) #e.body])}
      if entries.len()>0{counter(footnote).update(n=>n - entries.len())}
    }
  }

  let artwork(p)=if p.kind==table{
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    table-body(p.body)
    if not p.above{v(4pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,above:4pt,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let author-details(a)={
    let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
    (units+("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)).join(", ")
  }
  let title-block()=block(width:100%,sticky:true,strong(meta.title))
  let title-page()={
    title-block()
    if named{
      block(authors.map(a=>a.name).join(", "))
      for a in authors{block([#a.name: #author-details(a)])}
      if corr!=none{block([Corresponding author: #corr.name: #author-details(corr)])}
      sect("Contact details","contact-details")
      sect("Author note","author-note")
      sect("Acknowledgements","acknowledgements")
    }
    let tk=if named{"source-note"}else{"source-note-blind"}
    if available(tk){s(tk);parbreak()}
  }
  let front()={
    title-page()
    if available("abstract"){heading(numbering:none)[Abstract];s("abstract")}
    if has(g("trial_registration")){block([Trial registration: #g("trial_registration")])}
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])}
  }
  let declaration-key(k)=if named{k}else{k+"-blind"}
  let declarations()={
    heading(numbering:none)[Statements and Declarations]
    let decl(t,k)=if available(k){heading(level:2,numbering:none,t);s(k);parbreak()}
    if named{decl("Funding","funding")}
    let ethics=declaration-key("ethics")
    if available(ethics) or (available("body") and g("article_type",d:"research") in ("research","method","short")){heading(level:2,numbering:none)[Statement of Animal Ethics];s(ethics);parbreak()}
    let coi=declaration-key("conflicts")
    if available("body") or available(coi){heading(level:2,numbering:none)[Conflict of Interest Statement];s(coi);parbreak()}
    decl("Author contributions",declaration-key("author-contributions"))
    decl("Data availability",declaration-key("data-availability"))
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:10pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let bare-content(input)={
    if input==none{return}
    if mode not in ("main","complete","figures","tables"){return input}
    let bits=input.at("children",default:(input,))
    for x in bits{
      if x.func()==table{
        pdf.artifact([#metadata((kind:table,n:none,body:x,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<bspi-art>])
        
      }else{x}
    }
  }
  let source()={
    let body=s("body")
    let items=if has(body){body.at("children",default:(body,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let ai()=if available(declaration-key("ai-declaration")){heading(level:2,numbering:none)[AI use declaration];s(declaration-key("ai-declaration"));parbreak()}
    oni-run-in-headings({for (i,x) in items.enumerate(){if stop!=none and stop==i{ai()};bare-content(x)};if stop==none{ai()}},levels:(4,5))
    bare-content(s("figures"));bare-content(s("tables"))
    if available("appendix"){{
      set heading(numbering:"A.1",supplement:[Appendix]);counter(heading).update(0)
      show heading.where(level:1):it=>block(width:100%,sticky:true,[Appendix #counter(heading).display(it.numbering). #it.body])
      bare-content(s("appendix"))
    }}
  }
  let only-art(input)={
    if not has(input){return}
    for x in input.at("children",default:(input,)){
      let child=x.at("child",default:none)
      if x.func() in (figure,table,(context none).func()) or (child!=none and child.func()==(context none).func()){x}
    }
  }
  let art-source()={for k in ("body","figures","tables","appendix"){only-art(s(k))}}
  let capture(body,source-only:false)={
    show figure:f=>context{
      if f.kind==image or f.kind==table{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:title,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement))<bspi-art>])
        if not source-only{block(width:100%,[#f.supplement #if n!=none{n} [follows the references.]])}
      }else if not source-only{f}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<bspi-art>]);}
    if source-only{
      set heading(outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote.entry:none
      pdf.artifact(body)
    }else{body}
  }
  let captions()=context{
    let rec=query(<bspi-art>).map(m=>m.value)
    if rec.any(r=>r.kind==table and r.title!=none) or available("table-legends"){pagebreak(weak:true);heading(numbering:none)[Table captions];for r in rec.filter(r=>r.kind==table){if r.title!=none{block([#r.supplement #if r.n!=none{r.n}. #r.title])}};s("table-legends")}
    if rec.any(r=>r.kind==image and r.title!=none) or available("figure-legends"){pagebreak(weak:true);heading(numbering:none)[Figure legends];for r in rec.filter(r=>r.kind==image){if r.title!=none{block([#r.supplement #if r.n!=none{r.n}. #r.title])}};s("figure-legends")}
  }
  let art(kind)=context{
    for (i,r) in query(<bspi-art>).map(m=>m.value).filter(r=>r.kind==kind).enumerate(){
      if i>0{pagebreak(weak:true)}
      if r.n!=none{block(width:100%,sticky:true,[#strong([#r.supplement #r.n]) #if r.title!=none{r.title}])}
      if r.kind==table{table-body(r.body)}else{r.body}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      {show footnote:f=>f.body;r.footnotes}
    }
  }
  let supplement()={
    title-block();block([Mammalian Biology]);if named and corr!=none{block([#corr.name: #author-details(corr)])};heading(numbering:none)[Supplementary online material]
    set figure(numbering:"S1")
    show figure.where(kind:table):set figure(numbering:"S1")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set math.equation(numbering:"(S1)");counter(math.equation).update(0)
    s("supplement");s("supplementary-caption")
  }
  if mode=="title"{title-page();return}
  if mode=="cover"{title-block();if named{if corr!=none{block([#corr.name: #author-details(corr)])};sect("Cover letter","cover-letter");sect("Previous reviews","previous-reviews");sect("Response to reviewers","response-to-reviewers")};return}
  if mode=="supplement"{supplement();refs();return}
  if mode in ("figures","tables"){capture(art-source(),source-only:true);art(if mode=="figures"{image}else{table});return}
  front();capture(source());sect("Additional notes","notes");declarations();refs()
  if available("figure-legends"){sect("Additional figure captions","figure-legends")};if available("table-legends"){sect("Additional table captions","table-legends")}
  context{if query(<bspi-art>).any(m=>m.value.kind==image){pagebreak(weak:true);heading(numbering:none)[Figures];art(image)}
  if query(<bspi-art>).any(m=>m.value.kind==table){pagebreak(weak:true);heading(numbering:none)[Tables];art(table)}}
  if ("supplement","supplementary-caption").any(available){
    if mode=="complete"{pagebreak(weak:true);supplement()}
    else{block([Supplementary material is supplied separately.]);sect("Supplementary material captions","supplementary-caption")}
  }
  if named and (available("cover-letter") or available("previous-reviews") or available("response-to-reviewers")){if mode=="complete"{sect("Cover letter","cover-letter");sect("Previous reviews","previous-reviews");sect("Response to reviewers","response-to-reviewers")}else{block([The cover letter and any previous reviews and responses accompany the manuscript separately.])}}
}
