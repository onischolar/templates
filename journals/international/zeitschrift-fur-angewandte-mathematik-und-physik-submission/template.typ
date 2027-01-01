#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("competing-interests", "competing-interests-blind"), ("data-availability", "data-availability-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  show:oni-academic-defaults
  let named=not meta.is_blind
  let mode=meta.at("document_part",default:"main")
  let details-at-end=meta.at("author_position",default:"title")=="class-end"
  let venue="Zeitschrift für angewandte Mathematik und Physik"
  let authors=if named{meta.authors}else{()}
  let s(key)=slots.at(key,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let unit(a)=a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(has).dedup()
  let units=authors.map(unit).flatten().dedup()
  let marked=authors.filter(a=>a.at("corresponding",default:false))
  let fallback=authors.find(a=>has(a.at("email",default:"")))
  let contacts=if marked.len()==0 and fallback!=none{(fallback,)}else{marked}
  set document(title:meta.title,author:authors.map(a=>a.name))
  let name-line()={
    if authors.len()>0{
      block(width:100%,below:5pt,text(size:11.96pt,authors.map(a=>{
        let marks=unit(a).map(u=>numbering("a",units.position(b=>b==u)+1))
        [#a.name#if marks.len()>0{super(marks.join(","))}#if a in contacts{super("*")}]
      }).join(", ")))
      for (i,u) in units.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      for a in contacts{if a.at("email",default:"")!=""{[#a.name: #link("mailto:"+a.email,a.email)];parbreak()}}
      for a in authors{
        if true{
          let fields=("department","location","address").map(k=>a.at(k,default:"")).filter(has).dedup()
          if fields.len()>0{[#a.name: #fields.join(", ")];parbreak()}
        }
        if has(a.at("orcid",default:"")){[#a.name, ORCID: #a.orcid];parbreak()}
      }
    }
  }
  let part(k,t)=if has(s(k)){heading(numbering:none,t);s(k)}
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set figure.caption(separator:[ ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set block(above:8pt,below:8pt)
  set table(align:left+top,inset:4pt)
  set math.equation(numbering:n=>numbering("(1.1)",calc.max(1,counter(heading).get().first(default:0)),n))
  let body-table(body)=context{
    let start=here()
    counter("sciento-table-note").update(0)
    {
      show footnote:f=>{
        counter("sciento-table-note").step()
        context{let mark=numbering("a",counter("sciento-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<sciento-table-note>]}
      }
      body
    }
    context{
      let ns=query(selector(<sciento-table-note>).after(start).before(here()))
      for m in ns{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
      if ns.len()>0{counter(footnote).update(n=>n - ns.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<sciento-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show: oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let fig-size=9.96pt
  show figure.caption:set text(size:fig-size)
  show table:set text(size:fig-size)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show footnote.entry:set text(size:7.97pt)
  let lead=1.99pt
  set page(width:193mm,height:260mm,margin:(x:19mm,y:21mm),numbering:"1",number-align:top+right)
  set text(font:latin-serif.slice(4),size:9.96pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:8mm,all:false),leading:lead,spacing:lead,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:9.96pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:14pt,below:7pt,sticky:true)
  show heading.where(level:1):set text(size:11.96pt)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"bold")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set heading(numbering:none)
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  show heading.where(level:1):it=>{
    if it.numbering!=none {counter(math.equation).update(0)}
    it
  }
  let title-info()={
    v(65pt)
    block(width:100%,below:20pt,sticky:true,text(size:16.94pt,weight:"bold",meta.title))
    {set par(first-line-indent:0pt,justify:false)
    if details-at-end and mode in ("main","complete"){if named{block(text(size:11.96pt,authors.map(a=>a.name).join(", ",last:" and ")))}}else{name-line()}}
    let k=if named{"source-note"}else{"source-note-blind"}
    if has(s(k)){footnote(numbering:n=>"")[#s(k)]}
    if named{part("acknowledgements",[Acknowledgements])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){heading(numbering:none)[References];if has(s("bibliography")){render-bib(s("bibliography"),size:8.97pt,leading:1.99pt,entry-spacing:2pt,hanging-indent:12pt)}else{s("bib_manual")}}
  let supplement()={
    block(width:100%,text(size:16.94pt,weight:"bold",meta.title));name-line();block(venue)
    heading(numbering:none)[Supplementary information];set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    s("supplement");part("supplementary-caption",[Supplementary material captions])
  }
  if mode=="cover"{title-info();if named{part("cover-letter",[Cover letter])};return}
  if mode=="title"{title-info();return}
  if mode=="supplement"{supplement();refs();return}
  title-info()
  block(width:100%,inset:(x:8mm),{set text(size:8.97pt);set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  if has(s("abstract")){[#strong[Abstract.] #s("abstract")];parbreak()}
  if meta.keywords_list.len()>0{block(below:5pt,[*Keywords:* #meta.keywords_list.join(" · ")])}
  if has(meta.at("msc",default:"")) or has(s("abstract")){block(below:8pt,[*Mathematics Subject Classification:* #meta.at("msc",default:"")])}})
  counter(footnote).update(0)
  let render-body()=oni-run-in-headings({
    let b=s("body")
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
    let ai()={let k=if named{"ai-declaration"}else{"ai-declaration-blind"};if has(s(k)){heading(level:2,numbering:none)[AI use declaration];s(k);parbreak()}}
    for (i,x) in items.enumerate(){if stop!=none and i==stop{ai()};x}
    if stop==none{ai()}
  },levels:(3,4,5))
  render-body()
  s("figures");s("tables")
  part("notes",[Additional notes])
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    set math.equation(numbering:n=>numbering("(A.1)",calc.max(1,counter(heading).get().first(default:0)),n))
    oni-run-in-headings(s("appendix"),levels:(3,4,5))
  }
  if has(s("body")) or has(s("abstract")){
    heading(numbering:none)[Statements and Declarations]
    for (title,k) in (("Funding","funding"),("Ethics approval","ethics"),("Consent","consent"),("Data availability","data-availability"),("Materials availability","materials-availability"),("Code availability","code-availability"),("Author contributions","author-contributions"),("Competing interests","competing-interests")){
      let key=if named or k in ("competing-interests","data-availability"){k}else{k+"-blind"}
      if has(s(key)) or k in ("data-availability","competing-interests"){heading(level:2,numbering:none,title);s(key);parbreak()}
    }
  }
  refs()
  if details-at-end and named{name-line()}
  if named and has(s("cover-letter")){if mode=="complete"{pagebreak(weak:true);part("cover-letter",[Cover letter])}else{block([The cover letter accompanies the submission separately.])}}
  part("figure-legends",[Figure legends]);part("table-legends",[Table legends])
  if mode!="complete" or not has(s("supplement")){part("supplementary-caption",[Supplementary material captions])}
  if has(s("supplement")){if mode=="complete"{pagebreak(weak:true);supplement()}else{block([Supplementary information is supplied separately.])}}
}
