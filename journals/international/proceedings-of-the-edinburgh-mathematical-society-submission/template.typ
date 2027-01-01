#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let key(k)=if named{k}else{k+"-blind"}
  let mode=m("document_part",d:"main")
  let venue="Proceedings of the Edinburgh Mathematical Society"
  let marked=people.filter(a=>a.at("corresponding",default:false))
  let fallback=people.find(a=>has(a.at("email",default:"")))
  let corr(a)=a in marked or (marked.len()==0 and fallback==a)
  let units(a)=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(left:105pt,right:106pt,top:120pt,bottom:125pt),numbering:"1",number-align:bottom+center,header:context{
    if counter(page).get().first()>1{align(center,text(size:10pt,if has(m("short_title")){m("short_title")}else{meta.title}))}
  })
  set text(font:("Latin Modern Roman",)+latin-serif,size:10pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:2pt,first-line-indent:10pt,justify:true)
  set par.line(numbering:"1",numbering-scope:"document") if m("line_numbers",d:true) and mode in ("main","complete")
  set heading(numbering:"1.1.")
  show heading:set text(size:10pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:10pt,below:5pt,sticky:true)
  
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)):set text(size:10pt)
  let statement=figure.where(kind:"theorem").or(figure.where(kind:"lemma"),figure.where(kind:"proposition"),figure.where(kind:"corollary"),figure.where(kind:"definition"),figure.where(kind:"example"),figure.where(kind:"remark"),figure.where(kind:"algorithm"))
  show heading.where(level:1):h=>{if h.numbering!=none{counter(math.equation).update(0)};h}
  let step-statement(x)=x
  let number-statements(doc)=if has(doc){doc}
  show figure.where(kind:"theorem").or(figure.where(kind:"lemma"),figure.where(kind:"proposition"),figure.where(kind:"corollary")):f=>{
    set text(style:"italic");show strong:set text(style:"normal");f
  }
  set footnote(numbering:"1")
  show footnote.entry:set text(size:9pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.75pt,spacing:3pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  set table(align:left+top,inset:4pt)
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:n=>numbering("(1.1)",calc.max(1,counter(heading).get().first(default:0)),n),number-align:right)
  let table-notes(body)=context{
    let start=here()
    counter("pems-table-note").update(0)
    {
      show footnote:f=>{
        counter("pems-table-note").step()
        context{let mark=numbering("a",counter("pems-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<pems-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<pems-table-note>).after(start).before(here()))
      for x in ns{block(width:100%,above:4pt,[#super(x.value.mark) #x.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<pems-table-note>).any(x=>x.value.loc==e.note.location()){e}}
  let plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.has("children"){c.children.map(plain).join("")}else if c.has("body"){plain(c.body)}else{""}
  show:oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,align(center,text(size:10pt,[#strong([#p.number.]) #p.title#if p.title!=none and not plain(p.title).ends-with("."){[.]}])));if p.translated!=none{block(text(size:10pt,p.translated))}}else{p.captions}}
    if p.above{captions;v(4pt,weak:true)}
    if p.kind==table{table-notes(p.body)}else{p.body}
    if not p.above{v(4pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let part(label,k)=if present(k){heading(numbering:none,label);number-statements(s(k));parbreak()}
  let title()={
    block(width:100%,below:14pt,align(center,text(size:12pt,weight:"bold",upper(meta.title))))
    if has(m("subtitle")){block(width:100%,below:8pt,align(center,text(m("subtitle"))))}
  }
  let authors-top()=if named{
    set par(first-line-indent:0pt,spacing:4pt)
    for a in people{
      let fields=units(a)+("department","location","address").map(k=>a.at(k,default:"")).filter(has)
      block(width:100%,below:2pt,align(center,strong(upper(a.name))))
      block(width:100%,below:8pt,align(center,[#fields.dedup().join(", ")#if has(a.at("email",default:"")){[ (#a.email)]}#if corr(a){[ (Corresponding author)]}]))
    }
  }
  let contact()=if named{
    for a in people{
      let fields=units(a)+("department","location","address").map(k=>a.at(k,default:"")).filter(has)
      block(width:100%,[ #upper(a.name)#if fields.len()>0{[, #fields.dedup().join(", ")]}#if corr(a){[ (Corresponding author)]} ])
      if has(a.at("email",default:"")){block([e-mail: #a.email])}
      if has(a.at("orcid",default:"")){block([ORCID: #if a.orcid.starts-with("http"){a.orcid}else{"https://orcid.org/"+a.orcid}])}
      v(8pt)
    }
  }
  let front()={
    set par(first-line-indent:0pt,justify:false)
    title();authors-top()
    if present(key("source-note")){footnote(numbering:n=>"")[#s(key("source-note"))]}
    let ab=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if ab.any(present){block(width:100%,{
      [*Abstract* ]
      for k in ab{if present(k){number-statements(s(k));parbreak()}}
    })}
    if meta.keywords_list.len()>0{block(width:100%,text(size:8pt,[*Keywords:* #meta.keywords_list.join("; ")]))}
    block(width:100%,text(size:8pt,[*2010 Mathematics subject classification:* #m("msc")]))
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none,[References])
    if present("bibliography"){render-bib(s("bibliography"),size:9pt,leading:2pt,entry-spacing:3pt,hanging-indent:16pt)}else{s("bib_manual")}
  }
  let declarations()={
    if named{part("Acknowledgements","acknowledgements")}
    for (label,k) in (("Author contributions","author-contributions"),("Competing interests","competing-interests"),("Funding","funding"),("Data availability","data-availability"),("Ethics","ethics"),("Consent","consent"),("Materials availability","materials-availability"),("Code availability","code-availability")){if present(key(k)){part(label,key(k))}}
    if named and people.any(a=>has(a.at("orcid",default:""))){heading(numbering:none)[ORCID iDs];for a in people{if has(a.at("orcid",default:"")){block([#a.name: #if a.orcid.starts-with("http"){a.orcid}else{"https://orcid.org/"+a.orcid}])}}}
  }
  let body()=oni-run-in-headings({
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[Materials and Methods],[Methodology]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let ai()=if present(key("ai-declaration")){heading(level:2,numbering:none)[AI use declaration];s(key("ai-declaration"));parbreak()}
    for (i,x) in items.enumerate(){if stop!=none and i==stop{ai()};step-statement(x)}
    if stop==none{ai()}
  },levels:(4,5))
  let appendix()=if present("appendix"){{
    counter(heading).update(0);counter(math.equation).update(0)
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    let letter(n)=numbering("A",calc.max(1,counter(heading).get().first(default:0)))+str(n)
    set math.equation(numbering:n=>"("+letter(n)+")")
    show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:letter)
    for k in ("theorem","lemma","proposition","corollary","definition","example","remark","algorithm"){counter(figure.where(kind:k)).update(0)}
    show statement:set figure(numbering:letter)
    show heading.where(level:1):h=>{counter(math.equation).update(0);block(width:100%,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]))}
    number-statements(s("appendix"))
  }}
  let only-art(input)={
    if not has(input){return}
    for x in input.at("children",default:(input,)){
      let child=x.at("child",default:none)
      if x.func() in (figure,table,(context none).func()) or (child!=none and child.func()==(context none).func()){x}
    }
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:());if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  if mode in ("figures","accessibility"){
    {
      show figure:f=>context{
        if f.kind==image{
          let p=oni-parts(f)
          let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
          pdf.artifact([#metadata((n:n,supplement:f.supplement,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},alt:graphic-alt(if p==none{f.body}else{p.body}).filter(x=>has(x) and x!=number-text(if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title})).dedup()))<pems-art>])
        }
      }
      show table:none
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote.entry:none
      pdf.artifact({
        for k in ("body","figures","tables"){only-art(s(k))}
        if present("appendix"){
          counter(figure.where(kind:image)).update(0)
          counter("appendix-art-title").update(0)
          show figure.where(kind:image):set figure(numbering:n=>numbering("A",calc.max(1,counter("appendix-art-title").get().first()))+str(n))
          for x in s("appendix").at("children",default:(s("appendix"),)){
            if x.func()==heading and x.at("depth",default:1)==1{counter("appendix-art-title").step()}else{only-art(x)}
          }
        }
      })
    }
    context for (i,r) in query(<pems-art>).map(x=>x.value).enumerate(){
      if i>0 and mode=="figures"{pagebreak(weak:true)}
      if r.n!=none{block(width:100%,sticky:true,[#r.supplement #r.n. #if r.title!=none{r.title}])}
      if mode=="figures"{r.body}else{block([*Alt text:* #if r.alt.len()>0{r.alt.join("; ")}else{[Please provide a description of this figure.]}])}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      {show footnote:f=>f.body;r.footnotes}
    }
    if mode=="accessibility"{part("Table descriptions","table-descriptions");part("Media descriptions","media-descriptions")}else{part("Figure legends","figure-legends")};return
  }
  let supplement()={
    title();block(venue);authors-top();contact();heading(numbering:none)[Supplementary material]
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    number-statements(s("supplement"));part("Supplementary captions","supplementary-caption")
  }
  if mode=="cover"{title();authors-top();contact();if named{part("Cover letter","cover-letter")};return}
  if mode=="supplement"{supplement();refs();return}
  front();counter(footnote).update(0)
  part("List of symbols","symbols");body();number-statements(s("figures"));number-statements(s("tables"));part("Additional notes","notes")
  declarations();refs();appendix();part("Figure legends","figure-legends");part("Table legends","table-legends")
  if mode=="complete" and present("supplement"){pagebreak(weak:true);supplement()}
  else if present("supplement"){block([Supplementary material is supplied separately.])}
  if mode!="complete" or not present("supplement"){part("Supplementary captions","supplementary-caption")}
  if mode=="complete"{part("Table descriptions","table-descriptions");part("Media descriptions","media-descriptions")}else if present("table-descriptions") or present("media-descriptions"){block([Accessibility descriptions are supplied separately.])}
  if named and present("cover-letter"){if mode=="complete"{part("Cover letter","cover-letter")}else{block([The cover letter accompanies the submission separately.])}}
}
