#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let s(k)=slots.at(if meta.is_blind and k in ("data-availability","competing-interests"){k+"-blind"}else{k},default:none)
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let affiliations=people.map(units).flatten().dedup()
  let contacts=people.filter(a=>a.at("corresponding",default:false))
  if contacts.len()==0 {
    let eligible=people.filter(a=>has(a.at("email",default:"")))
    if eligible.len()>0{contacts=(eligible.first(),)}
  }
  let lead=if g("double_spacing",d:false){13pt}else{1.5pt}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+right)
  set text(font:("Helvetica",)+latin-sans,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead+4pt,justify:false,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,above:lead+8pt,below:lead+3pt,sticky:true)
  show heading.where(level:1):set text(size:11pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(leading:lead,spacing:lead)
  show figure.caption:set align(left)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:2pt,spacing:3pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:9pt)
  let section(label,k)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let title-page()={
    if has(meta.title){block(width:100%,sticky:true,text(size:14pt,weight:"bold",meta.title))}
    if has(g("article_category")){block(width:100%,text(style:"italic",g("article_category")))}
    if people.len()>0{
      block(width:100%,sticky:affiliations.len()>0,people.map(a=>{
        let n=units(a).map(u=>str(affiliations.position(x=>x==u)+1))
        [#a.name#if n.len()>0{super(n.join(","))}#if a in contacts{super("*")}]
      }).join(", "))
      for (i,u) in affiliations.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
      for a in contacts {
        block(width:100%,[#strong[Correspondence:] #a.name#if has(a.at("email",default:"")){[, #a.email]}])
      }
      if has(g("correspondence_address")){block(width:100%,g("correspondence_address"))}
      for a in people{
        if has(a.at("orcid",default:"")){block(width:100%,[#a.name: ORCID #a.orcid])}
      }
    }
  }
  let graph()=if has(s("graphical-abstract")){
    heading(numbering:none)[Graphical abstract]
    {
      set figure(numbering:none)
      show figure:f=>f.body
      align(center,s("graphical-abstract"))
    }
  }
  let additional()=if has(s("abstract-additional")){
    let language=g("additional_abstract_language")
    let code=g("additional_abstract_code")
    heading(numbering:none)[Abstract in #if has(language){language}else{[an additional language]}]
    if code in ("ja","ko","zh-TW"){oni-passage(code,s("abstract-additional"),kind:"sans")}
    else{
      set text(lang:code.split("-").first()) if code.split("-").first().len() in (2,3)
      s("abstract-additional")
    }
  }
  let refs-list()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(slots.bibliography,size:10pt,leading:lead,entry-spacing:lead+2pt)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:[Appendix])
    let doc=s("appendix")
    let items=doc.fields().at("children",default:(doc,))
    let index=0
    if not items.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1){heading(numbering:none)[Appendix A]}
    for node in items{
      if node.func()==heading and node.fields().at("depth",default:0)==1{
        index+=1
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        node
      }else{
        let n=calc.max(index,1)
        set figure(numbering:i=>numbering("A.1",n,i))
        set math.equation(numbering:i=>[(#numbering("A.1",n,i))])
        node
      }
    }
  }
  if mode=="additional-abstract"{additional()}
  else if mode=="supplement"{
    if has(meta.title){block(width:100%,strong(meta.title))}
    section([Supporting information],"supporting-information")
    if has(s("supporting-information")){refs-list()}
  }else{
    title-page()
    section([Abstract],"abstract")
    graph()
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join(", ")])}
    s("body")
    section([Tables],"tables")
    section([Figures],"figures")
    if named{
      section([Acknowledgements],"acknowledgements")
      section([Funding],"funding")
      section([Author contributions],"author-contributions")
    }
    section([Conflict of interest],"competing-interests")
    heading(numbering:none)[Data availability statement]
    if has(s("data-availability")){s("data-availability")}
    else if g("no_new_data",d:false){[Data sharing is not applicable to this article as no new data were created or analyzed in this study.]}
    section([AI use disclosure],"ai-declaration")
    refs-list()
    appendix()
    if mode=="complete"{
      additional()
      section([Supporting information],"supporting-information")
    }else{
      if has(s("abstract-additional")){block(width:100%)[The additional-language abstract is supplied separately.]}
      if has(s("supporting-information")){block(width:100%)[Supporting information is supplied separately.]}
    }
  }
}
