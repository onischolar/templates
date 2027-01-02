#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let soils=g("target_journal",d:"soil-nutrition")=="soil-nutrition"
  let kind=g("article_type",d:"research")
  let named=not meta.is_blind
  let a=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let has(x)=x not in (none,"",[],[ ],())
  let s(k)=slots.at(if meta.is_blind and k in ("competing-interests","data-availability","funding","author-contributions","ethics","consent","ai-declaration","materials-availability","code-availability"){k+"-blind"}else{k},default:none)
  let lead=4pt
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1")
  set text(font:latin-serif,size:10pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:15pt,all:false),justify:false)
  set heading(numbering:none)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set par(first-line-indent:0pt,justify:false)
  show heading:set text(size:11pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic",weight:"bold")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):h=>[#strong(h.body). ]
  set math.equation(numbering:"(1)")
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set figure.caption(separator:[ ])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:4pt,stroke:(x:none,y:.5pt))
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,justify:false)
  show figure:set block(above:8pt,below:8pt)
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let body-table(body)=context{
    let start=here()
    counter("struct-basic-table-note").update(0)
    {
      show footnote:f=>{
        counter("struct-basic-table-note").step()
        context{
          let mark=numbering("a",counter("struct-basic-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<struct-basic-table-note>]
        }
      }
      body
    }
    context{
      let notes=query(selector(<struct-basic-table-note>).after(start).before(here()))
      for m in notes{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
    }
  }
  set footnote(numbering:n=>{
    let count=query(selector(<struct-basic-table-note>).before(here())).len()
    numbering("1",calc.max(1,n - count))
  })
  show footnote.entry:f=>context{if not query(<struct-basic-table-note>).any(m=>m.value.loc==f.note.location()){f}}
  show:oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    let contents={
      if p.above{captions;v(5pt,weak:true)}
      p.body
      if not p.above{v(5pt,weak:true);captions}
      if p.note!=none{block(p.note)}
    }
    if p.kind==table{body-table(contents)}else{contents;p.footnotes}
  })
  let sec(k,title,required:false)=if has(s(k)) or required{heading(numbering:none,outlined:false,title);s(k)}
  let title-page(abstract:false)={
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    if soils and has(meta.title){block(width:100%,text(size:10pt,("research":[Original Article],"short":[Short Communication],"review":[Review],"technical":[Technical Note],"letter":[Letter to the Editor]).at(kind,default:[Original Article])))}
    if has(meta.title){block(width:100%,below:14pt,align(center,text(size:16pt,weight:"bold",meta.title)))}
    if named{
      let units(x)=x.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
      let orgs=a.map(units).flatten().dedup()
      if a.len()>0{
        block(width:100%,a.map(x=>[#x.name#if units(x).len()>0{super(units(x).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}#if x.at("corresponding",default:false){super("*")}]).join(", "))
        for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
        let selected=a.filter(x=>x.at("corresponding",default:false))
        let emails=a.filter(x=>has(x.at("email",default:"")))
        if selected.len()==0 and emails.len()>0{selected=(emails.first(),)}
        for x in selected{if has(x.at("email",default:"")){block(width:100%,[*Corresponding author:* #x.name, #x.email])}}
        for x in a{
          if has(x.at("note",default:"")){block(width:100%,x.note)}
          if has(x.at("present_address",default:"")){block(width:100%,[#x.name, Present address: #x.present_address])}
          if has(x.at("orcid",default:"")){block(width:100%,[#x.name, ORCID: #x.orcid])}
          let address=("department","location","address").map(k=>x.at(k,default:"")).filter(has).dedup()
          if address.len()>0{block(width:100%,[#x.name: #address.join(", ")])}
        }
      }
      s("contact-details")
      sec("acknowledgements",[Acknowledgments])
    }
    if abstract{
      heading(numbering:none,outlined:false)[Abstract]
      s("abstract")
      for (k,label) in (("abstract-purpose",[Purpose]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusion",[Conclusion])){
        if has(s(k)) or not has(s("abstract")){block(width:100%,above:3pt,[#strong(label) #s(k)])}
      }
      if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
    }
    v(16pt,weak:true)
  }
  let declarations()={
    let portal=not soils and not named and mode=="main"
    if not portal or ("funding","competing-interests","author-contributions","data-availability","materials-availability","code-availability","ethics","consent").any(k=>has(s(k))){heading(numbering:none,outlined:false)[Statements and Declarations]}
    for (k,title,required) in (("funding",[Funding],false),("competing-interests",[Competing Interests],not portal),("author-contributions",[Author Contributions],false),("data-availability",[Data Availability],false),("materials-availability",[Materials Availability],false),("code-availability",[Code Availability],false),("ethics",[Ethics approval],false),("consent",[Consent],false)){
      if has(s(k)) or required{heading(level:2,numbering:none,outlined:false,title);s(k)}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let appendices()=if has(s("appendix")){
    let ap=s("appendix")
    let nodes=ap.at("children",default:(ap,))
    let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      counter(heading).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading(level:1)[Appendix]}
        oni-run-in-headings(nodes.slice(if i==0{0}else{cuts.at(i)},cuts.at(i+1,default:nodes.len())).join(),levels:(4,5,6))
      }
    }
  }
  if mode=="title"{title-page();return}
  if mode=="graphical-abstract"{show figure.where(kind:image):f=>f.body;s("graphical-abstract");return}
  if mode=="declarations"{title-page();declarations();return}
  if mode=="cover"{if named{title-page();s("cover-letter")};return}
  if mode=="supplement"{
    if has(meta.title){heading(numbering:none,outlined:false,meta.title)}
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    sec("supplement",[Supplementary Information])
    sec("supplementary-caption",[Supplementary captions])
    refs()
    return
  }
  title-page(abstract:true)
  if has(s("graphical-abstract")){
    heading(numbering:none,outlined:false)[Graphical Abstract]
    {show figure.where(kind:image):f=>f.body;s("graphical-abstract")}
    counter(figure.where(kind:image)).update(0)
  }
  if soils and kind=="review" and g("review_toc",d:true){outline(title:[Contents],depth:3)}
  counter(footnote).update(0)
  let body=s("body")
  let nodes=if has(body){body.at("children",default:(body,))}else{()}
  let method=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology"))
  let with-ai={
    if method!=none and has(s("ai-declaration")){
      let next=nodes.slice(method+1).position(e=>e.func()==heading and e.depth==1)
      let stop=if next==none{nodes.len()}else{method+1+next}
      nodes.slice(0,stop).join()
      sec("ai-declaration",[AI use declaration])
      nodes.slice(stop).join()
    }else{body;sec("ai-declaration",[AI use declaration])}
  }
  oni-run-in-headings(with-ai,levels:(4,5,6))
  s("tables")
  s("figures")
  appendices()
  declarations()
  refs()
  if mode=="complete"{
    sec("supplement",[Supplementary Information])
    sec("supplementary-caption",[Supplementary captions])
    if named{sec("cover-letter",[Cover letter])}
  }else if has(s("supplement")) or has(s("supplementary-caption")){[Supplementary information is supplied separately.];parbreak()}
}
