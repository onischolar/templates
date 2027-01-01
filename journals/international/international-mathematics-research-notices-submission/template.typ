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
  let venue="International Mathematics Research Notices"
  let marked=people.filter(a=>a.at("corresponding",default:false))
  let fallback=people.find(a=>has(a.at("email",default:"")))
  let corr(a)=a in marked or (marked.len()==0 and fallback==a)
  let units(a)=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
  let orgs=people.map(units).flatten().dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(width:189mm,height:246mm,margin:(inside:17mm,outside:15mm,top:25pt,bottom:54pt),header:context{
    let p=counter(page).get().first();set text(size:8pt)
    let label=if p==1{[International Mathematics Research Notices]}else{if calc.odd(p){m("short_title",d:meta.title)}else{if named{people.map(a=>a.name).join(", ")}else{meta.title}}}
    grid(columns:(1fr,1fr),align:(left,right),if calc.odd(p){label}else{str(p)},if calc.odd(p){str(p)}else{label})
  })
  set text(font:latin-sans,size:8.5pt,lang:"en",region:"US",top-edge:.8em,bottom-edge:0pt)
  set par(leading:4.7pt,spacing:4.7pt,first-line-indent:12pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:10pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,above:12pt,below:8pt,sticky:true)
  
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)):set text(size:10pt)
  let shared=counter("imrn-statements")
  let statement=figure.where(kind:"theorem").or(figure.where(kind:"lemma"),figure.where(kind:"proposition"),figure.where(kind:"corollary"),figure.where(kind:"example"),figure.where(kind:"remark"),figure.where(kind:"algorithm"),figure.where(kind:"definition"))
  show heading.where(level:2):h=>{if h.numbering!=none{shared.update(0)};h}
  show heading.where(level:1):h=>{if h.numbering!=none{shared.update(0);counter(math.equation).update(0)};block(width:100%,sticky:true,align(left,[#if h.numbering!=none{[#context counter(heading).display(h.numbering) ]}#h.body]))}
  show statement:set figure(numbering:n=>numbering("1.1",..(counter(heading).get().slice(0,calc.min(2,counter(heading).get().len())).filter(x=>x>0)+(calc.max(1,shared.get().first()),))))
  let step-statement(x)={
    if x.func()==figure and x.kind in ("theorem","lemma","proposition","corollary","example","remark","algorithm","definition"){shared.step()}
    x
  }
  let number-statements(doc)=if has(doc){for x in doc.at("children",default:(doc,)){step-statement(x)}}
  show figure.where(kind:"theorem").or(figure.where(kind:"lemma"),figure.where(kind:"proposition"),figure.where(kind:"corollary")):f=>{
    set text(style:"italic");show strong:set text(style:"normal");f
  }
  set footnote(numbering:"1")
  show footnote:f=>[ (#f.body)]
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
    counter("imrn-table-note").update(0)
    {
      show footnote:f=>{
        counter("imrn-table-note").step()
        context{let mark=numbering("a",counter("imrn-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<imrn-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<imrn-table-note>).after(start).before(here()))
      for x in ns{block(width:100%,above:4pt,[#super(x.value.mark) #x.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{none}
  let plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.has("children"){c.children.map(plain).join("")}else if c.has("body"){plain(c.body)}else{""}
  let caption-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let kids=c.at("children",default:());if c.has("body"){kids.push(c.body)}
    kids.map(caption-alt).flatten()
  }
  show:oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,align(center,text(size:10pt,[#strong([#p.number.]) #p.title#if p.title!=none and not plain(p.title).ends-with("."){[.]}])));if p.translated!=none{block(text(size:10pt,p.translated))}}else{p.captions}}
    if p.kind==image{
      if p.number!=none{
        pdf.artifact([#metadata((n:p.number,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes,alt:caption-alt(p.body).filter(x=>has(x) and x!=number-text(p.title)).dedup()))<imrn-caption>])
      }
      p.body
      if p.number!=none{block(width:100%,align(left,[#strong(p.number).]))}else{p.captions;if p.note!=none{block(p.note)};p.footnotes}
    }else{
      if p.above{captions;v(4pt,weak:true)}
      if p.kind==table{table-notes(p.body)}else{p.body}
      if not p.above{v(4pt,weak:true);captions}
      if p.note!=none{block(p.note)}
      p.footnotes
    }
  })
  let part(label,k)=if present(k){heading(numbering:none,label);number-statements(s(k));parbreak()}
  let title()={
    block(width:100%,below:14pt,align(left,text(size:18pt,weight:"bold",meta.title)))
    if has(m("subtitle")){block(width:100%,below:8pt,align(left,text(size:13pt,m("subtitle"))))}
  }
  let authors-top()=if named{
    set par(first-line-indent:0pt,spacing:4pt)
    block(width:100%,below:10pt,align(left,text(size:10pt,people.map(a=>[#a.name#let ids=units(a).map(u=>str(orgs.position(x=>x==u)+1));#if ids.len()>0 or corr(a){super((ids+(if corr(a){("*",)}else{()})).join(","))}]).join(", "))))
    for (i,u) in orgs.enumerate(){block(width:100%,align(left,text(size:9pt,[#super(str(i+1)) #u])))}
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
    v(6pt);block(line(length:100%,stroke:.45pt));v(12pt);title();authors-top();contact()
    if present(key("source-note")){block(s(key("source-note")))}
    let ab=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if ab.any(present){block(width:100%,{
      set text(size:9pt)
      strong[Abstract.] + [ ]
      for k in ab{if present(k){number-statements(s(k));parbreak()}}
    })}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none,align(center,[References]))
    if present("bibliography"){render-bib(s("bibliography"),size:9pt,leading:2.5pt,entry-spacing:2.5pt,hanging-indent:14pt)}else{s("bib_manual")}
  }
  let declarations()={
    for (label,k) in (("Funding","funding"),("Author contributions","author-contributions"),("Data availability","data-availability"),("Ethics","ethics"),("Consent","consent"),("Materials availability","materials-availability"),("Code availability","code-availability")){if present(key(k)){part(label,key(k))}}
    if named{part("Acknowledgements","acknowledgements")}
    if present(key("competing-interests")){part("Competing interests",key("competing-interests"))}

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
    shared.update(0);counter(math.equation).update(0)
    set heading(numbering:"1.1",supplement:[Appendix])
    show statement:set figure(numbering:n=>numbering("1.1",..(counter(heading).get().slice(0,calc.min(2,counter(heading).get().len())).filter(x=>x>0)+(calc.max(1,shared.get().first()),))))
    show heading.where(level:1):h=>{shared.update(0);block(width:100%,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]))}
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
  if mode in ("figures","captions"){
    {
      show figure:f=>context{
        if f.kind==image{
          let p=oni-parts(f)
          let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
          pdf.artifact([#metadata((n:n,supplement:f.supplement,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},alt:graphic-alt(if p==none{f.body}else{p.body}).filter(x=>has(x) and x!=number-text(if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title})).dedup()))<imrn-art>])
        }
      }
      show table:none
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote.entry:none
      pdf.artifact({for k in ("body","figures","tables","appendix"){only-art(s(k))}})
    }
    context for (i,r) in query(<imrn-art>).map(x=>x.value).enumerate(){
      if i>0 and mode=="figures"{pagebreak(weak:true)}
      if r.n!=none{block(width:100%,sticky:true,[#r.supplement #r.n. #if r.title!=none{r.title}])}
      if mode=="figures"{r.body};block([*Alt text:* #if r.alt.len()>0{r.alt.join("; ")}else{[Please provide an informative Alt text description for this figure.]}])
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      {show footnote:f=>f.body;r.footnotes}
    }
    part("Figure legends","figure-legends");if mode=="captions"{part("Table descriptions","table-descriptions");part("Media descriptions","media-descriptions")};return
  }
  let caption-sheet()=context{
    let cs=query(<imrn-caption>).map(x=>x.value)
    if cs.len()>0 or (mode!="supplement" and (present("figure-legends") or present("table-descriptions") or present("media-descriptions"))){
      pagebreak(weak:true);heading(numbering:none)[Figure captions]
      for c in cs{
        block(width:100%,sticky:true,[#strong(c.n). #if c.title!=none{c.title}])
        if c.translated!=none{block(c.translated)}
        if c.note!=none{block(c.note)}
        c.footnotes
        block([*Alt text:* #if c.alt.len()>0{c.alt.join("; ")}else{[Please provide an informative Alt text description for this figure.]}]);parbreak()
      }
      if mode!="supplement"{part("Figure legends","figure-legends");part("Table descriptions","table-descriptions");part("Media descriptions","media-descriptions")}
    }
  }
  let supplement()={
    title();block(venue);authors-top();contact();heading(numbering:none)[Supplementary material]
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    number-statements(s("supplement"));part("Supplementary captions","supplementary-caption")
  }
  if mode=="cover"{title();authors-top();contact();if named{part("Cover letter","cover-letter")};return}
  if mode=="supplement"{supplement();refs();caption-sheet();return}
  front();counter(footnote).update(0)
  part("List of symbols","symbols");body();number-statements(s("figures"));number-statements(s("tables"));part("Additional notes","notes")
  appendix();part("Table legends","table-legends");declarations();refs()
  if mode=="complete" and present("supplement"){pagebreak(weak:true);supplement()}
  else if present("supplement"){block([Supplementary material accompanies the submission separately.])}
  if mode!="complete" or not present("supplement"){part("Supplementary captions","supplementary-caption")}
  if named and present("cover-letter"){if mode=="complete"{part("Cover letter","cover-letter")}else{block([The cover letter accompanies the submission separately.])}}
  caption-sheet()
}
