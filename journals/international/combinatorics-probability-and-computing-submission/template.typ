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
  let venue="Combinatorics, Probability and Computing"
  let marked=people.filter(a=>a.at("corresponding",default:false))
  let fallback=people.find(a=>has(a.at("email",default:"")))
  let corr(a)=a in marked or (marked.len()==0 and fallback==a)
  let units(a)=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(width:174mm,height:247mm,margin:(inside:43.2pt,outside:53.8pt,top:64pt,bottom:42pt),header:context{
    let p=counter(page).get().first();set text(size:8pt)
    let label=if p==1{[Combinatorics, Probability and Computing]}else{if calc.odd(p){m("short_title",d:meta.title)}else{if named{people.map(a=>a.name).join(", ")}else{meta.title}}}
    grid(columns:(1fr,1fr),align:(left,right),if calc.odd(p){label}else{str(p)},if calc.odd(p){str(p)}else{label})
  })
  set text(font:latin-serif,size:10.21pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:1.5pt,spacing:1.5pt,first-line-indent:9pt,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(font:latin-sans,size:10.46pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:12pt,below:8pt,sticky:true)
  
  show heading.where(level:2):set text(font:latin-sans,size:9.46pt,style:"italic")
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)):set text(font:latin-sans,size:9.46pt,style:"italic")
  let shared=counter("cpc-statements")
  let definitions=counter("cpc-definitions")
  let remarks=counter("cpc-remarks")
  let statement=figure.where(kind:"theorem").or(figure.where(kind:"lemma"),figure.where(kind:"proposition"),figure.where(kind:"corollary"),figure.where(kind:"example"),figure.where(kind:"algorithm"))
  show heading.where(level:1):h=>{if h.numbering!=none{shared.update(0);definitions.update(0);remarks.update(0);counter(math.equation).update(0)};block(width:100%,sticky:true,align(left,[#if h.numbering!=none{[#context counter(heading).display(h.numbering) ]}#h.body]))}
  show statement:set figure(numbering:n=>numbering("1.1",calc.max(1,counter(heading).get().first(default:0)),calc.max(1,shared.get().first())))
  show figure.where(kind:"definition"):set figure(numbering:n=>numbering("1.1",calc.max(1,counter(heading).get().first(default:0)),calc.max(1,definitions.get().first())))
  show figure.where(kind:"remark"):set figure(numbering:n=>numbering("1.1",calc.max(1,counter(heading).get().first(default:0)),calc.max(1,remarks.get().first())))
  let step-statement(x)={
    if x.func()==figure and x.kind=="remark"{remarks.step()}
    if x.func()==figure and x.kind=="definition"{definitions.step()}
    if x.func()==figure and x.kind in ("theorem","lemma","proposition","corollary","example","algorithm"){shared.step()}
    x
  }
  let number-statements(doc)=if has(doc){for x in doc.at("children",default:(doc,)){step-statement(x)}}
  show figure.where(kind:"theorem").or(figure.where(kind:"lemma"),figure.where(kind:"proposition"),figure.where(kind:"corollary")):f=>{
    set text(style:"italic");show strong:set text(style:"normal");f
  }
  set footnote(numbering:"1")
  show footnote.entry:set text(size:8pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  set table(align:left+top,inset:4pt,stroke:(x:none,y:.5pt))
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set math.equation(numbering:n=>numbering("(1.1)",calc.max(1,counter(heading).get().first(default:0)),n),number-align:right)
  let table-notes(body)=context{
    let start=here()
    counter("cpc-table-note").update(0)
    {
      show footnote:f=>{
        counter("cpc-table-note").step()
        context{let mark=numbering("a",counter("cpc-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<cpc-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<cpc-table-note>).after(start).before(here()))
      for x in ns{block(width:100%,above:4pt,[#super(x.value.mark) #x.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<cpc-table-note>).any(x=>x.value.loc==e.note.location()){e}}
  let plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.has("children"){c.children.map(plain).join("")}else if c.has("body"){plain(c.body)}else{""}
  show:oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,align(left,text(size:8.97pt,[#strong([#p.number.]) #p.title#if p.title!=none and not plain(p.title).ends-with("."){[.]}])));if p.translated!=none{block(text(size:10pt,p.translated))}}else{p.captions}}
    if p.above{captions;v(4pt,weak:true)}
    if p.kind==table{table-notes(p.body)}else{p.body}
    if not p.above{v(4pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let part(label,k)=if present(k){heading(numbering:none,label);number-statements(s(k));parbreak()}
  let title()={
    block(width:100%,below:14pt,align(left,text(font:latin-sans,size:15.94pt,weight:"medium",meta.title)))
    if has(m("subtitle")){block(width:100%,below:8pt,align(center,text(size:12pt,m("subtitle"))))}
  }
  let authors-top()=if named{
    set par(first-line-indent:0pt,spacing:4pt)
    block(width:100%,below:10pt,align(left,text(size:10pt,people.map(a=>[#upper(a.name)#let ids=units(a).map(u=>str(orgs.position(x=>x==u)+1));#if ids.len()>0 or corr(a){super((ids+(if corr(a){("*",)}else{()})).join(","))}]).join(", "))))
    for (i,u) in orgs.enumerate(){block(width:100%,align(left,text(size:8pt,[#super(str(i+1)) #u])))}
  }
  let contact()=if named{
    for a in people{
      let fields=("department","location","address").map(k=>a.at(k,default:"")).filter(has)
      block(width:100%,[ #upper(a.name)#if fields.len()>0{[, #fields.dedup().join(", ")]}#if corr(a){[ (Corresponding author)]} ])
      if has(a.at("email",default:"")){block([e-mail: #a.email])}
      if has(a.at("orcid",default:"")){block([ORCID: #if a.orcid.starts-with("http"){a.orcid}else{"https://orcid.org/"+a.orcid}])}
      v(8pt)
    }
  }
  let front()={
    set par(first-line-indent:0pt,justify:false)
    v(12pt);title();authors-top();contact()
    if present(key("source-note")){block(s(key("source-note")))}
    let ab=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if ab.any(present){block(width:100%,{
      set text(size:8.97pt)
      strong[Abstract.] + [ ]
      for k in ab{if present(k){number-statements(s(k));parbreak()}}
    })}
    if meta.keywords_list.len()>0 or has(m("msc")) or has(m("msc_secondary")){
      footnote(numbering:n=>[],{
        if meta.keywords_list.len()>0{block([_Keywords:_ #meta.keywords_list.join("; ")])}
        if has(m("msc")) or has(m("msc_secondary")){block([_2020 Mathematics subject classification:_ #m("msc")#if has(m("msc_secondary")){[; #m("msc_secondary")] }])}
      });counter(footnote).update(0)
    }
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none,align(center,[References]))
    if present("bibliography"){render-bib(s("bibliography"),size:8pt,leading:2pt,entry-spacing:2pt,hanging-indent:14pt)}else{s("bib_manual")}
  }
  let declarations()={
    if named{part("Acknowledgements","acknowledgements")}
    if present(key("funding")){part("Funding statement",key("funding"))}
    else if m("no_funding",d:false){heading(numbering:none)[Funding statement];[This work received no specific grant from any funding agency, commercial or not-for-profit sectors.];parbreak()}
    else{heading(numbering:none)[Funding statement]}
    if present(key("data-availability")){part("Data availability",key("data-availability"))}else{heading(numbering:none)[Data availability]}
    for (label,k) in (("Author contributions","author-contributions"),("Ethics","ethics"),("Consent","consent"),("Materials availability","materials-availability"),("Code availability","code-availability")){if present(key(k)){part(label,key(k))}}
    if present(key("competing-interests")){part("Competing interests",key("competing-interests"))}
    else if m("no_conflict",d:false){heading(numbering:none)[Competing interests];[The author(s) declare none.];parbreak()}
    else{heading(numbering:none)[Competing interests]}
  }
  let body()=oni-run-in-headings({
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[Materials and Methods],[Methodology]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let ai()=if present(key("ai-declaration")){heading(level:2,numbering:none)[AI use declaration];s(key("ai-declaration"));parbreak()}
    for (i,x) in items.enumerate(){if stop!=none and i==stop{ai()};step-statement(x)}
    if stop==none{ai()}
  },levels:(3,4,5))
  let appendix()=if present("appendix"){{
    counter(heading).update(0);shared.update(0);definitions.update(0);remarks.update(0);counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show statement:set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first(default:0)),calc.max(1,shared.get().first())))
    show figure.where(kind:"definition"):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first(default:0)),calc.max(1,definitions.get().first())))
    show figure.where(kind:"remark"):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first(default:0)),calc.max(1,remarks.get().first())))
    show heading.where(level:1):h=>{shared.update(0);definitions.update(0);remarks.update(0);block(width:100%,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]))}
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
          pdf.artifact([#metadata((n:n,supplement:f.supplement,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},alt:graphic-alt(if p==none{f.body}else{p.body}).filter(x=>has(x) and x!=number-text(if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title})).dedup()))<cpc-art>])
        }
      }
      show table:none
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote.entry:none
      pdf.artifact({for k in ("body","figures","tables","appendix"){only-art(s(k))}})
    }
    context for (i,r) in query(<cpc-art>).map(x=>x.value).enumerate(){
      if i>0 and mode=="figures"{pagebreak(weak:true)}
      if r.n!=none{block(width:100%,sticky:true,[#r.supplement #r.n. #if r.title!=none{r.title}])}
      if mode=="figures"{r.body}else{block([*Alt text:* #if r.alt.len()>0{r.alt.join("; ")}else{[Please provide a description for this figure.]}])}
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
  appendix();part("Figure legends","figure-legends");part("Table legends","table-legends");declarations();refs()
  if mode=="complete" and present("supplement"){pagebreak(weak:true);supplement()}
  else if present("supplement"){block([Supplementary material accompanies the submission separately.])}
  if mode!="complete" or not present("supplement"){part("Supplementary captions","supplementary-caption")}
  if mode=="complete"{part("Table descriptions","table-descriptions");part("Media descriptions","media-descriptions")}
  else if present("table-descriptions") or present("media-descriptions"){block([Accessibility descriptions accompany the submission separately.])}
  if m("colour_print",d:"unspecified")!="unspecified"{block([Figure colour: #if m("colour_print")=="online"{[Colour online only]}else{[Colour in print and online]}])}
  if named and present("cover-letter"){if mode=="complete"{part("Cover letter","cover-letter")}else{block([The cover letter accompanies the submission separately.])}}
}
