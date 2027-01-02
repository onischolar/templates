#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let named=not meta.is_blind
  let a=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let has(x)=x not in (none,"",[],[ ],())
  let s(k)=slots.at(if meta.is_blind and k in ("competing-interests","data-availability","funding","author-contributions","ethics","consent","ai-declaration","materials-availability","code-availability"){k+"-blind"}else{k},default:none)
  let lead=15.6pt
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1")
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic",weight:"bold")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set figure.caption(separator:[ ])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:4pt,stroke:(x:none,y:.5pt))
  show figure.caption:set text(size:12pt)
  show table:set text(size:12pt)
  show table.cell:set par(leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  let body-table(body)=context{
    let start=here()
    counter("jctr-table-note").update(0)
    {
      show footnote:f=>{
        counter("jctr-table-note").step()
        context{
          let mark=numbering("a",counter("jctr-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<jctr-table-note>]
        }
      }
      body
    }
    context{
      let notes=query(selector(<jctr-table-note>).after(start).before(here()))
      for m in notes{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
      if notes.len()>0{counter(footnote).update(n=>n - notes.len())}
    }
  }
  show footnote.entry:f=>context{if not query(<jctr-table-note>).any(m=>m.value.loc==f.note.location()){f}}
  show:oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{body-table(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  let sec(k,title,required:false)=if has(s(k)) or required{heading(numbering:none,outlined:false,title);s(k)}
  let title-page()={
    let type=g("article_type",d:"research")
    if type!="research"{block(width:100%,align(center,("applications":"Applications","review":"Review","short":"Short communication").at(type,default:"Research")))}
    if has(meta.title){block(width:100%,below:14pt,align(center,text(size:16pt,weight:"bold",meta.title)))}
    if named{
      let units(x)=x.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
      let orgs=a.map(units).flatten().dedup()
      if a.len()>0{
        for x in a{
          block(width:100%,above:4pt,below:4pt)[
            #set par(leading:3pt,spacing:3pt)
            #strong(x.name)#if x.at("corresponding",default:false){[ (Corresponding author)]}
            #let details=("job_title","position","department","location","address","phone","fax","email","orcid","present_address").map(k=>x.at(k,default:"")).filter(has).dedup()
            #let lines=(units(x)+details).dedup()
            #if lines.len()>0{linebreak();lines.join([; ])}
            #if has(x.at("note",default:"")){footnote(x.note)}
          ]
        }
        let selected=a.filter(x=>x.at("corresponding",default:false))
        let emails=a.filter(x=>has(x.at("email",default:"")))
        if selected.len()==0 and emails.len()>0{block(width:100%,[*Corresponding author:* #emails.first().name, #emails.first().email])}
      }
      s("contact-details")
      sec("author-contributions",[Author contributions])
    }else{sec("author-contributions",[Author contributions])
    }
  }
  let declarations()={
    heading(numbering:none,outlined:false)[Declarations]
    for (k,title,required) in (("funding",[Funding],false),("competing-interests",[Competing interests],true),("data-availability",[Data availability],false),("materials-availability",[Materials availability],false),("code-availability",[Code availability],false)){
      if has(s(k)) or required{heading(level:2,numbering:none,outlined:false,title);s(k)}
    }
    if has(s("ethics")) or has(s("consent")){
      heading(numbering:none,outlined:false)[Compliance with Ethical Standards]
      sec("ethics",[Ethics approval])
      sec("consent",[Consent])
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}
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
        nodes.slice(if i==0{0}else{cuts.at(i)},cuts.at(i+1,default:nodes.len())).join()
      }
    }
  }
  if mode=="title"{title-page();return}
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
  title-page()
  sec("abstract",[Abstract])
  if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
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
  with-ai
  s("tables")
  s("figures")
  appendices()
  if named{sec("acknowledgements",[Acknowledgments])}
  declarations()
  refs()
  if mode=="complete"{
    sec("supplement",[Supplementary Information])
    sec("supplementary-caption",[Supplementary captions])
    if named{sec("cover-letter",[Cover letter])}
  }else{sec("supplement",[Supplementary Information]);sec("supplementary-caption",[Supplementary captions])}
}
