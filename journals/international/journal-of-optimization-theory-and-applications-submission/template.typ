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
  let typ=meta.at("article_type",default:"research")
  let key(k)=if named{k}else{k+"-blind"}
  let venue="Journal of Optimization Theory and Applications"
  let marked=people.filter(a=>a.at("corresponding",default:false))
  let fallback=people.find(a=>has(a.at("email",default:"")))
  let corr(a)=a in marked or (marked.len()==0 and a==fallback)
  let units(a)=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(left:72pt,right:210mm - 72pt - 119mm,top:31.4mm,bottom:71.6mm),numbering:"1",number-align:top+left)
  set text(font:latin-serif.slice(4),size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:5pt,first-line-indent:15pt,justify:true)
  set heading(numbering:(..n)=>if n.pos().len()<=3{numbering("1.1.1",..n.pos())}else{none})
  show heading:set text(size:10pt,weight:"bold")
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
    counter("jota-table-note").update(0)
    {
      show footnote:f=>{
        counter("jota-table-note").step()
        context{let mark=numbering("a",counter("jota-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<jota-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<jota-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,text(size:8pt,[#super(m.value.mark) #m.value.body]))}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<jota-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,text(size:8.5pt,[#strong(p.number) #p.title]));if p.translated!=none{block(text(size:8.5pt,p.translated))}}else{p.captions}}
    if p.above{captions;v(4pt,weak:true)}
    if p.kind==table{table-notes(p.body)}else{p.body}
    if not p.above{v(4pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let part(label,k)=if present(k){heading(numbering:none,label);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:16pt,text(size:12pt,weight:"bold",meta.title))}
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
    v(35pt)
    title()
    if people.len()>0{block(width:100%,below:18pt,people.map(a=>a.name).join(" · "))}
    if named and people.len()>0{
      place(bottom + left, float:true, clearance:6pt, block(width:100%,{
        set text(size:8pt,top-edge:1em,bottom-edge:0pt)
        set par(leading:2pt,spacing:3pt,first-line-indent:0pt,justify:false)
        identity()
      }))
    }
    if present(key("source-note")){footnote(numbering:n=>"")[#s(key("source-note"))]}
    let ab=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if ab.any(present){block(width:100%,{
      strong[Abstract ];for k in ab{if present(k){s(k);parbreak()}}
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
    let doc=s("appendix")
    let items=doc.at("children",default:(doc,))
    let count=items.filter(it=>it.func()==heading and it.at("depth",default:1)==1).len()
    set heading(supplement:[Appendix],numbering:if count>1{"A.1"}else{none})
    counter(heading).update(0)
    show heading.where(level:1):h=>block(width:100%,above:10pt,below:7pt,sticky:true,text(weight:"bold",[#if count>1{[Appendix #counter(heading).display(h.numbering)]}else{[Appendix]}#if has(h.body){[: #h.body]}]))
    if count==0{heading[ ]}
    oni-run-in-headings(doc,levels:(4,5))
  }}
  part("Additional notes","notes")
  if present("body") or present("abstract"){
    heading(numbering:none)[Declarations]
    for (label,k) in (("Funding","funding"),("Competing interests","competing-interests"),("Author contributions","author-contributions"),("Ethics approval","ethics"),("Consent","consent"),("Data availability","data-availability"),("Materials availability","materials-availability"),("Code availability","code-availability")){
      if k=="competing-interests" or (k=="data-availability" and typ=="research"){heading(numbering:none,label);s(key(k));parbreak()}else{part(label,key(k))}
    }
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
