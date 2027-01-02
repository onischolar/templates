#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let named=not meta.is_blind
  let a=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let article-type=g("article_type",d:"research")
  let has(x)=x not in (none,"",[],[ ],())
  let s(k)=slots.at(if meta.is_blind and k in ("competing-interests","data-availability","funding","author-contributions","ethical-considerations","consent-participate","consent-publication","ai-declaration"){k+"-blind"}else{k},default:none)
  let lead=15.6pt
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1")
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:15.6pt,first-line-indent:(amount:15pt,all:false),justify:false)
  set heading(numbering:none)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set par(first-line-indent:0pt,justify:false)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set block(above:10pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(style:"normal",weight:"bold")
  show heading.where(level:3):set text(style:"italic",weight:"bold")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):h=>[#strong(h.body). ]
  set math.equation(numbering:"(1)")
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set figure.caption(separator:[ ])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:4pt,stroke:(x:none,y:.5pt))
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,justify:false)
  show figure:set par.line(numbering:none)
  show figure:set block(above:8pt,below:8pt)
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:15.6pt)
  let body-table(body)=context{
    let start=here()
    counter("anr-table-note").update(0)
    {
      show footnote:f=>{
        counter("anr-table-note").step()
        context{
          let mark=numbering("a",counter("anr-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<anr-table-note>]
        }
      }
      body
    }
    context{
      let notes=query(selector(<anr-table-note>).after(start).before(here()))
      for m in notes{block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
    }
  }
  set footnote(numbering:n=>{
    let count=query(selector(<anr-table-note>).before(here())).len()
    numbering("1",calc.max(1,n - count))
  })
  show footnote.entry:f=>context{if not query(<anr-table-note>).any(m=>m.value.loc==f.note.location()){f}}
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
  let title-page(abstract:false,identities:true)={
    set par(first-line-indent:0pt,leading:lead,spacing:15.6pt,justify:false)
    block(width:100%,("research":[Research Article],"review":[Review],"perspectives":[Perspectives and Controversies]).at(article-type,default:[Research Article]))
    if has(meta.title){block(width:100%,below:14pt,align(center,text(size:16pt,weight:"bold",meta.title)))}
    if named and identities{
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
          let address=("department","location","address","phone").map(k=>x.at(k,default:"")).filter(has).dedup()
          if address.len()>0{block(width:100%,[#x.name: #address.join(", ")])}
        }
      }
      s("contact-details")

    }
    if abstract{
      sec("abstract",[Abstract])
      s("trial-registration")
      if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
    }
    v(16pt,weak:true)
  }
  let declarations()={
    if named{sec("acknowledgements",[Acknowledgements])}
    sec("author-contributions",[Author Contributions])
    heading(numbering:none,outlined:false)[Statements and Declarations]
    for (k,title) in (("ethical-considerations",[Ethical considerations]),("consent-participate",[Consent to participate]),("consent-publication",[Consent for publication]),("competing-interests",[Declaration of conflicting interest]),("funding",[Funding statement]),("data-availability",[Data availability])){
      heading(level:2,numbering:none,outlined:false,title)
      if has(s(k)){s(k)}else{[Not applicable]}
      parbreak()
    }
    sec("ai-declaration",[AI use disclosure])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:15.6pt)}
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
  let body-content()={oni-run-in-headings(s("body"),levels:(4,5,6));s("tables");s("figures");appendices()}
  let figure-file(body)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((n:n,p:if p==none{f.body}else{p.body}))<anr-img>])
    }
    show figure.where(kind:table):none
    show table:none
    show image:i=>pdf.artifact([#metadata((n:none,p:i))<anr-img>])
    show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
    show footnote:none
    pdf.artifact(body)
  }
  if mode=="figures"{
    figure-file(body-content())
    context for (i,x) in query(<anr-img>).map(m=>m.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      if x.n!=none{block([Figure #x.n])}
      align(center,x.p)
    }
    return
  }
  if mode=="title"{title-page();declarations();return}
  if mode=="declarations"{title-page();declarations();return}
  if mode=="cover"{if named{title-page();s("cover-letter")};return}
  if mode=="proposal"{if named{title-page();sec("presubmission-proposal",[Presubmission proposal])};return}
  if mode=="supplement"{
    if has(meta.title){heading(numbering:none,outlined:false,meta.title)}
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    sec("supplement",[Supplementary Information])
    sec("supplementary-caption",[Supplementary captions])
    refs()
    return
  }
  if named or mode=="complete"{
    title-page()
    declarations()
    if ("body","abstract","trial-registration","figures","tables","appendix","bibliography","bib_manual","supplement","supplementary-caption","cover-letter","presubmission-proposal").any(k=>has(s(k))){pagebreak(weak:true)}else{return}
  }
  title-page(abstract:true,identities:false)
  counter(footnote).update(0)
  body-content()
  refs()
  if mode=="complete"{
    sec("supplement",[Supplementary Information])
    sec("supplementary-caption",[Supplementary captions])
    if named{sec("cover-letter",[Cover letter]);sec("presubmission-proposal",[Presubmission proposal])}
  }else{
    if has(s("supplement")) or has(s("supplementary-caption")){[Supplementary information is supplied separately.];parbreak()}
    if named and has(s("cover-letter")){[The cover letter accompanies the submission separately.];parbreak()}
    if named and has(s("presubmission-proposal")){[The presubmission proposal is supplied separately.];parbreak()}
  }
}
