#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=meta.at("document_part",default:"main")
  
  let key(k)=if named{k}else{k+"-blind"}
  let venue="Constructive Approximation"
  let marked=people.filter(a=>a.at("corresponding",default:false))
  let fallback=people.find(a=>has(a.at("email",default:"")))
  let corr(a)=a in marked or (marked.len()==0 and a==fallback)
  let units(a)=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center,header:context{let short=meta.at("short_title",default:"");if has(short){align(center,text(size:9pt,short))}})
  set text(font:latin-serif.slice(4),size:11pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:2.6pt,spacing:6pt,first-line-indent:1em,justify:true)
  set heading(numbering:(..n)=>if n.pos().len()<=3{numbering("1.1.1",..n.pos())}else{none})
  show heading:set text(size:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:10pt,below:7pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  set footnote(numbering:"1")
  show footnote.entry:set text(size:8pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:2pt,spacing:3pt,first-line-indent:0pt)
  let envs=("theorem","proposition","lemma","corollary","example","definition","remark","proof")
  show heading.where(level:1):h=>{
    if h.numbering!=none{for k in envs{counter(figure.where(kind:k)).update(0)}}
    h
  }
  show figure.where(kind:"theorem").or(figure.where(kind:"proposition")).or(figure.where(kind:"lemma")).or(figure.where(kind:"corollary")).or(figure.where(kind:"example")).or(figure.where(kind:"definition")).or(figure.where(kind:"remark")):set figure(numbering:n=>numbering("1.1",calc.max(1,counter(heading).get().first(default:0)),n))
  show figure.where(kind:"theorem").or(figure.where(kind:"proposition")).or(figure.where(kind:"lemma")).or(figure.where(kind:"corollary")).or(figure.where(kind:"example")):it=>{
    set text(style:"italic")
    show strong:set text(style:"normal")
    it
  }
  show figure.where(kind:"proof").or(figure.where(kind:"remark")):it=>{
    show strong:set text(style:"italic",weight:"regular")
    it
  }
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  set table(align:left+top,inset:4pt)
  show table:set text(size:9pt)
  show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  let table-notes(body)=context{
    let start=here()
    counter("ca-table-note").update(0)
    {
      show footnote:f=>{
        counter("ca-table-note").step()
        context{let mark=numbering("a",counter("ca-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<ca-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<ca-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,text(size:8pt,[#super(m.value.mark) #m.value.body]))}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<ca-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,text(size:8.5pt,[#strong(p.number) #p.title]));if p.translated!=none{block(text(size:8.5pt,p.translated))}}else{p.captions}}
    if p.above{captions;v(4pt,weak:true)}
    if p.kind==table{table-notes(p.body)}else if p.kind==image and mode=="main"{block([The figure is supplied separately.])}else{p.body}
    if not p.above{v(4pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let part(label,k)=if present(k){heading(numbering:none,label);s(k);parbreak()}
  let title()={
    if has(meta.title){block(width:100%,below:14pt,align(center,text(size:17pt,meta.title)))}
    if has(meta.at("subtitle",default:"")){block(width:100%,below:8pt,align(center,text(size:12pt,meta.subtitle)))}
  }
  let identity()=if named{
    for a in people{
      block(width:100%,below:3pt,{
        strong(a.name);if corr(a){[ (Corresponding author)]};parbreak()
        for u in units(a){u;parbreak()}
        for k in ("department","location","address","email","orcid"){
          let v=a.at(k,default:"");if has(v){v;parbreak()}
        }
      })
    }
  }
  let front()={
    set par(first-line-indent:0pt,justify:false)
    v(6pt)
    title()
    if named and people.len()>0{block(width:100%,below:12pt,align(center,identity()))}
    if present(key("source-note")){footnote(numbering:n=>"")[#s(key("source-note"))]}
    let ab=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if ab.any(present){block(width:100%,inset:(x:12pt),{
      set text(size:9pt)
      align(center,strong[Abstract]);parbreak();for k in ab{if present(k){s(k);parbreak()}}
    })}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])}
    if has(meta.at("msc",default:"")){block(width:100%,[*Mathematics Subject Classification:* #meta.at("msc",default:"")])}
    v(8pt)
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:9pt,leading:2pt,entry-spacing:3pt,hanging-indent:15pt)}else{s("bib_manual")}
  }
  if mode=="cover"{title();identity();if named{part("Cover letter","cover-letter")};return}
  if mode=="supplement"{title();block(venue);identity();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");part("Supplementary material captions","supplementary-caption");refs();return}
  let only-art(input)={
    if not has(input){return}
    for x in input.at("children",default:(input,)){
      let child=x.at("child",default:none)
      if x.func() in (figure,table,(context none).func()) or (child!=none and child.func()==(context none).func()){x}
    }
  }
  if mode=="figures"{
    {
      show figure:f=>context{
        if f.kind==image{
          let p=oni-parts(f)
          let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
          pdf.artifact([#metadata((n:n,supplement:f.supplement,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes}))<ca-art>])
        }
      }
      show table:none
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote.entry:none
      pdf.artifact({for k in ("body","figures","tables","appendix"){only-art(s(k))}})
    }
    context{
      for (i,r) in query(<ca-art>).map(m=>m.value).enumerate(){
        if i>0{pagebreak(weak:true)}
        if r.n!=none{block(width:100%,sticky:true,[#r.supplement #r.n. #if r.title!=none{r.title}])}
        r.body
        if r.translated!=none{block(r.translated)}
        if r.note!=none{block(r.note)}
        {show footnote:f=>f.body;r.footnotes}
      }
    }
    part("Additional figure legends","figure-legends")
    return
  }
  front()
  counter(footnote).update(0)
  part("List of symbols","symbols")
  oni-run-in-headings({
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let ai()=if present(key("ai-declaration")){heading(level:2,numbering:none)[AI use declaration];s(key("ai-declaration"));parbreak()}
    for (i,x) in items.enumerate(){if stop!=none and i==stop{ai()};x}
    if stop==none{ai()}
  },levels:(4,5))
  s("figures");s("tables")
  if named and present("acknowledgements"){
    heading(numbering:none)[Acknowledgments]
    set text(size:9pt);s("acknowledgements");parbreak()
  }
  if present("appendix"){{
    set heading(supplement:[Appendix],numbering:"A.1")
    counter(heading).update(0)
    s("appendix")
  }}
  part("Additional notes","notes")
  heading(numbering:none)[Declarations]
    for (label,k) in (("Funding","funding"),("Competing interests","competing-interests"),("Author contributions","author-contributions"),("Ethics approval","ethics"),("Consent","consent"),("Data availability","data-availability"),("Materials availability","materials-availability"),("Code availability","code-availability")){
    if k=="data-availability"{heading(numbering:none,label);s(key(k));parbreak()}else{part(label,key(k))}
  }
  refs()
  part("Additional figure legends","figure-legends")
  part("Table legends","table-legends")
  if mode!="complete" or not present("supplement"){part("Supplementary material captions","supplementary-caption")}
  if present("supplement"){if mode=="complete"{
    pagebreak(weak:true);title();block(venue);identity()
    heading(numbering:none)[Supplementary material]
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    s("supplement");part("Supplementary material captions","supplementary-caption")
  }else{block([Supplementary material is supplied separately.])}}
  if named and present("cover-letter"){if mode=="complete"{part("Cover letter","cover-letter")}else{block([The cover letter accompanies the submission separately.])}}
}
