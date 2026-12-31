#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let has(x)=x not in (none,"",[],(),[ ])
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(if meta.is_blind and k in ("ethics","consent","consent-publication","conflicts","funding","data-availability","ai-declaration"){k+"-blind"}else{k},default:[])
  let a=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:.85em,bottom-edge:-.15em)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:15.6pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  set figure(numbering:"1",gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:6pt)
  set table(align:left+top,stroke:none,inset:(x:5pt,y:7.8pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)")
  let head(t)=heading(numbering:none,outlined:false,t)
  let sec(k,l,required:false)={if required or has(s(k)){head(l);s(k)}}
  let units(x)=x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=a.map(units).flatten().dedup(key:u=>u.name)
  let marks(x)=units(x).map(u=>str(orgs.position(v=>v.name==u.name)+1)).join(",")
  let equal=a.filter(x=>x.at("equal_contribution",default:false))
  let title()={set par(first-line-indent:0pt);block(width:100%,text(weight:"bold",size:12pt,meta.title))}
  let identities()=if a.len()>0{
    set par(first-line-indent:0pt)
    for (i,x) in a.enumerate(){
      block(width:100%,[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in equal{super("†")}])
      if g("document_part",d:"main")=="title" and has(x.at("present_address",default:"")){block(width:100%,[Present address: #x.present_address])}
      if has(x.at("orcid",default:"")){block(width:100%,[ORCID: #x.orcid])}
      if has(x.at("note",default:"")){block(width:100%,x.note)}
    }
    for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u.name])}
    if equal.len()>1{block(width:100%,[† #equal.map(x=>x.name).join(", ") contributed equally.])}
    for x in a{
      if x.at("corresponding",default:false) or (not a.any(y=>y.at("corresponding",default:false)) and x==a.find(y=>has(y.at("email",default:"")))){
        block(width:100%,[#if x.at("corresponding",default:false){[Correspondence: ]}#x.name#if has(x.at("address",default:"")){[, #x.address]}#if has(x.at("email",default:"")){[, #x.email]}#if has(x.at("phone",default:"")){[, #x.phone]}])
      }
    }
    if has(s("contact-details")){s("contact-details")}
  }
  let title-page()={title();identities()}
  let abstracts()={
    if has(s("abstract")) or has(s("trial-registration")){head([Abstract]);s("abstract");if has(s("trial-registration")){block(width:100%,[*Trial registration:* #s("trial-registration")])}}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let declarations()={
    if not meta.is_blind{
      sec("acknowledgements",[Acknowledgments])
      if has(s("writing-assistance")){block(width:100%,[*Writing assistance:* #s("writing-assistance")])}
      sec("author-contributions",[Author Contributions],required:true)
    }
    head([Statements and Declarations])
    let entries=(
      ("ethics",[Ethical considerations],"ethics_not_required",[Ethical approval was not required.]),
      ("consent",[Consent to participate],"participation_na",[Not applicable]),
      ("consent-publication",[Consent for publication],"publication_na",[Not applicable]),
      ("conflicts",[Declaration of conflicting interest],"no_conflict",[The author(s) declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]),
      ("funding",[Funding statement],"no_funding",[The author(s) received no financial support for the research, authorship, and/or publication of this article.]),
      ("data-availability",[Data availability],"data_na",[Not applicable])
    )
    for (k,l,flag,neg) in entries{
      heading(level:2,numbering:none,outlined:false,l)
      if has(s(k)){s(k)}else if g(flag,d:false){neg}
    }
    sec("ai-declaration",[AI use disclosure])
    if not meta.is_blind{
      let present=a.filter(x=>has(x.at("present_address",default:"")))
      if present.len()>0{head([Present addresses]);for x in present{block([#x.name: #x.present_address])}}
    }
  }
  let body-with-ai()={
    let b=s("body")
    let nodes=b.at("children",default:(b,))
    let done=false
    for n in nodes{
      n
      if not done and n.func()==heading and lower(n.body.at("text",default:"")) in ("methods","materials and methods","material and methods","patients and methods"){
        if has(s("ethics")){block(width:100%,[*Ethics approval:* #s("ethics")])}
        done=true
      }
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true);head([References]);if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:18pt)}else{s("bib_manual")}
  }
  // Collect original numbered figures and raw tables only in the separate export.
  let source-art(content) = {

    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
      }
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    show selector(text).or(heading,ref,math.equation,list,enum,parbreak,raw,quote,line,rect,pagebreak):none
    set heading(bookmarked:false,outlined:false)
    show image:none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
    content
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=numbering("a",counter("export-table-note").get().first())
          [#super(emph(mark))#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(emph(m.value.mark)) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let separate-art(kind, legends:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#if kind==image{[Figure]}else{[Table]} #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none and legends{block(width:100%,above:if legends{15.6pt}else{6pt},caption)}
      if (legends or kind==table) and x.translated!=none{block(above:if legends{15.6pt}else{6pt},x.translated)}
      if (legends or kind==table) and x.note!=none{block(above:if legends{15.6pt}else{6pt},x.note)}
      if not legends{x.footnotes}
    }
  }
  let render-appendix() = {
      if has(s("appendix")) {
        let ap=s("appendix")
        let pieces=if ap.has("children"){ap.children}else{(ap,)}
        let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
        for i in range(calc.max(1,starts.len())) {
          let letter=numbering("A",i+1)
          let start=if i==0{0}else{starts.at(i)}
          let stop=starts.at(i+1,default:pieces.len())
          counter(heading).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(figure.where(kind:image)).update(0)
          counter(math.equation).update(0)
          {
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }

  let supplement-index()={
    show selector(text).or(heading,figure,table,ref,math.equation,list,enum,parbreak,raw,quote,line,rect,pagebreak):none
    set heading(bookmarked:false,outlined:false)
    show image:none
    pdf.artifact(render-appendix())
  }
  let part=g("document_part",d:"main")
  let review-supplement()={
    head([Supplemental Material]);s("supplementary")
  }
  if part=="cover"{title();head([Cover Letter]);if not meta.is_blind{s("cover-letter");sec("writing-assistance",[Writing assistance])};return}
  if part=="supplement"{
    title();head([Supplemental Material])
    show selector(figure.where(kind:table)).or(figure.where(kind:image),table):_=>pdf.artifact(block(width:100%)[Supplemental figures and tables are not accepted by this journal.])
    s("supplementary");return
  }
  if part in ("figures","tables"){
    set footnote.entry(separator:none)
    show footnote.entry:none
    source-art({body-with-ai();s("figures");s("tables")})
    separate-art(if part=="tables"{table}else{image})
    return
  }
  title-page()
  if part=="title"{return}
  abstracts();body-with-ai();s("figures");s("tables")
  if part=="complete"{render-appendix()}else{supplement-index()}
  sec("figure-legends",[Figure Legends])
  if has(s("body")) or has(s("ethics")) or has(s("consent")) or has(s("consent-publication")) or has(s("conflicts")) or has(s("funding")) or has(s("data-availability")){declarations()}
  refs()
  if part=="complete" and has(s("supplementary")){pagebreak(weak:true);review-supplement()}
  else{
    if has(s("appendix")){block(width:100%)[Appendices are not accepted for this article type.]}
    if has(s("supplementary")){block(width:100%)[Only eligible supplemental material is supplied separately; supplemental tables and figures are not accepted.]}
  }
}
