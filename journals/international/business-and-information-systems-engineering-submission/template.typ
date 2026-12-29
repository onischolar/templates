#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],(),[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let part=g("document_part",d:"main")
  let catchword=g("article_type",d:"research")=="catchword"
  let title=if has(meta.title){meta.title}else{""}
  set document(title:title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:25mm,bottom:20mm,left:25mm,right:25mm),numbering:"1",number-align:center)
  set text(font:latin-serif,size:11pt,top-edge:.85em,bottom-edge:-.15em,lang:"en")
  set par(justify:true,first-line-indent:0pt,leading:11pt * (1.5 * 1.15 - 1),spacing:6pt)
  set heading(numbering:"1.1")
  show heading:set text(size:11pt,weight:"bold")
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set block(above:12pt,below:0pt,sticky:true)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:4):set text(size:10pt)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(leading:11pt * (1.5 * 1.15 - 1),spacing:6pt,first-line-indent:0pt)
  show table.cell:set par(leading:2pt,spacing:2pt)
  let section(k,label)=if has(s(k)){
    heading(numbering:none,outlined:false,level:1,label)
    s(k)
  }
  let meta-line(label,body)=if has(body){
    set par(leading:2pt,spacing:0pt,justify:false)
    block(width:100%,above:6pt,below:6pt,sticky:true,text(size:10pt,weight:"bold",label))
    block(width:100%,text(size:10pt,body))
  }
  let title-block()={
    set par(leading:0pt,spacing:0pt,justify:false)
    if has(title){block(width:100%,below:6pt,text(size:12pt,weight:"bold",title))}
    if has(g("subtitle")){block(width:100%,below:6pt,text(size:12pt,weight:"bold",g("subtitle")))}
  }
  let address(a)={
    a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup().join("; ")
  }
  let title-page()={
    set par(justify:false,leading:2pt,spacing:6pt)
    if has(title) or has(g("subtitle")){align(center,text(size:16pt,[#title#if has(title) and has(g("subtitle")){[ – ]}#g("subtitle")]));parbreak()}
    if named and authors.len()>0{
      meta-line([Authors],authors.map(a=>a.name).join(", "))
      meta-line([Author information],{
        for a in authors{
          block(width:100%,above:6pt,sticky:true,[#strong(a.name)#if a.at("corresponding",default:false){[ (corresponding author)]}])
          if has(address(a)){block(width:100%,address(a))}
          if has(a.at("address",default:"")) and a.at("address",default:"")!=address(a){block(width:100%,a.address)}
          if has(a.at("email",default:"")){block(width:100%,[Email: #a.email])}
        }
        if has(g("correspondence_address")){block(width:100%,g("correspondence_address"))}
      })
    }
  }
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false,level:1,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:1.65pt,entry-spacing:6pt,hanging-indent:1cm)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let app=s("appendix")
    let pieces=if app.has("children"){app.children}else{(app,)}
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{starts.at(i)}
      let stop=starts.at(i+1,default:pieces.len())
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[ — #h.body]}]))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if starts.len()==0{heading(level:1,[Appendix])}
        pieces.slice(start,stop).join()
      }
    }
  }
  let abstract-block()={
    let fields=(("abstract-problem",[Problem definition]),("abstract-relevance",[Relevance]),("abstract-methods",[Methodology]),("abstract-results",[Results]),("abstract-implications",[Managerial implications]))
    if has(s("abstract")) or fields.any(p=>has(s(p.first()))){
      if catchword and part=="main"{
        block(width:100%,text(style:"italic",[Catchword articles do not include an abstract. The content is retained in the complete proof.]))
      }else{
        meta-line([Abstract],{
          if has(s("abstract")){s("abstract")}
          for (key,label) in fields{
            if has(s(key)){block(width:100%,above:4pt,[#strong(label): #s(key)])}
          }
        })
      }
    }
  }
  let additional()={
    section("additional-information",[Additional information])
    section("questionnaire",[Questionnaire])
  }
  let cover()=if named{
    title-page()
    section("cover-letter",[Cover letter])
    section("cover-prior-work",[Prior work])
    section("cover-ai-disclosure",[AI tool disclosure])
  }
  if part=="title-page"{set page(numbering:none);title-page();return}
  if part=="cover-letter"{set page(numbering:none);cover();return}
  if part=="appendix"{
    title-block()
    if named and authors.len()>0{meta-line([Authors],authors.map(a=>a.name).join(", "))}
    appendix()
    bib()
    return
  }
  if part=="additional"{
    title-block()
    additional()
    bib()
    return
  }
  title-block()
  if named and authors.len()>0{
    meta-line([Authors],authors.map(a=>a.name).join(", "))
    if has(g("correspondence_address")){meta-line([Correspondence],g("correspondence_address"))}
  }
  abstract-block()
  let capitalize(k)={let chars=k.clusters();if chars.len()>0{upper(chars.first())+chars.slice(1).join("")}else{k}}
  if meta.keywords_list.len()>0{meta-line([Keywords],meta.keywords_list.map(capitalize).join("; "))}
  if named and has(s("acknowledgements")){meta-line([Acknowledgements],s("acknowledgements"))}
  s("body")
  section("questionnaire-extract",[Questionnaire extract])
  section("tables",[Tables])
  section("figures",[Figures])
  bib()
  if part=="main"{
    if has(s("appendix")){block(width:100%,text(style:"italic",[Appendix: supplied separately as electronic supplementary material.]))}
    if has(s("additional-information")) or has(s("questionnaire")){block(width:100%,text(style:"italic",[Additional information and the complete questionnaire are supplied separately.]))}
    if named and (has(s("cover-letter")) or has(s("cover-prior-work")) or has(s("cover-ai-disclosure"))){block(width:100%,text(style:"italic",[Cover letter: supplied separately.]))}
  }else if part=="complete"{
    if has(s("appendix")){pagebreak(weak:true);appendix()}
    if has(s("additional-information")) or has(s("questionnaire")){pagebreak(weak:true);additional()}
    if named and (has(s("cover-letter")) or has(s("cover-prior-work")) or has(s("cover-ai-disclosure"))){pagebreak(weak:true);cover()}
  }
}
