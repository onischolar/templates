#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:.5in))
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let p(k)=has(s(k))
  let mode=m("document_part",default:"main")
  let kind=m("article_type",default:"full")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:.5in,all:true),justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set block(above:20pt,below:12pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set text(weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):h=>underline(h.body)
  show figure.caption:set align(left)
  set figure.caption(separator:[. ])
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt)
  show footnote:f=>{
    counter("hhr-note").step()
    context{let n=counter("hhr-note").get().first();[#super(str(n))#metadata((n:n,body:f.body))<hhr-note>]}
  }
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:e=>[]
  let field(label,val)=if has(val){block(width:100%,[#label #val])}
  let part(k,label)=if p(k){heading(numbering:none,label);s(k);parbreak()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let safe-section(k,label)=if has(safe(k)){heading(numbering:none,label);safe(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(left,strong(meta.title)))}
  let article()=block((full:[Full Paper],student:[Student Essay],perspective:[Perspective Essay],viewpoint:[Viewpoint],letter:[Letter to the Editor],"book-review":[Book Review]).at(kind,default:[Full Paper]))
  let identity()=if named{
    set par(first-line-indent:0pt)
    if people.len()>0{block(width:100%,people.map(a=>a.name).join([, ],last:[, and ]))}
    for a in people{
      let units=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
      let roles=(a.at("degree",default:""),a.at("position",default:""),a.at("location",default:"")).filter(has)
      if units.len()>0 or roles.len()>0{block(width:100%,[#a.name, #if roles.len()>0{roles.join(", ")}#if roles.len()>0 and units.len()>0{[, ]}#units.join("; ").])}
    }
    part("author-bio",[Author bio lines])
    let cs=people.filter(a=>a.at("corresponding",default:false))
    if cs.len()==0{let es=people.filter(a=>has(a.at("email",default:"")));cs=es.slice(0,calc.min(1,es.len()))}
    for a in cs{block([Please address correspondence to #if people.len()==1{[the author]}else{a.name}. #if has(a.at("email",default:"")){[Email: #a.email.]}])}
    part("contact-details",[Contact details])
    field([Guarantor:],m("guarantor"));field([Group author:],m("group_name"));part("preferred-group-citation",[Preferred group citation])
  }
  let counts()={for (k,label) in (("word_count",[Word count:]),("abstract_word_count",[Abstract word count:]),("figure_count",[Number of figures:]),("table_count",[Number of tables:])){field(label,m(k))}}
  let conflicts()={
    heading(numbering:none)[Competing interests]
    if has(safe("conflicts")){safe("conflicts")}else if m("no_conflicts",default:false){[None declared.]};parbreak()
  }
  let abstract()={
    if p("abstract") and (kind in ("full","student") or mode=="complete"){part("abstract",[Abstract])}
    else if p("abstract"){block([This article type does not require an abstract. The complete manuscript retains it.])}
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  let body()={
    let v=s("body");let nodes=if has(v){v.at("children",default:(v,))}else{()}
    let method=nodes.position(x=>x.func()==heading and x.depth==1 and x.body in ([Methods],[Method],[Methodology],[Materials and Methods]))
    let after=if method==none{nodes.position(x=>x.func()==heading and x.depth==1 and x.body in ([Results],[Findings],[Discussion]))}else{let n=nodes.enumerate().find(x=>x.at(0)>method and x.at(1).func()==heading and x.at(1).depth==1);if n!=none{n.at(0)}}
    let ai()=if has(safe("ai-declaration")){if method==none{heading[Methods]};field([Use of AI tools:],safe("ai-declaration"))}
    for (i,x) in nodes.enumerate(){if i==after{ai()};x};if after==none{ai()}
    s("figures");s("tables")
  }
  let optional()={
    if named{part("acknowledgements",[Acknowledgments])}
    safe-section("disclaimer",[Disclaimer])
    if named{part("funding",[Funding])}
    safe-section("ethics",[Ethics approval])
    safe-section("translation",[Translation])
  }
  let references(after:none,manual:true)=context{
    let scope=selector(<hhr-note>).before(here())
    let boundary=if after!=none{query(<hhr-boundary>).find(x=>x.value==after)}else{none}
    let notes=query(if boundary==none{scope}else{scope.after(boundary.location())})
    if notes.len()>0 or (manual and (p("bib_manual") or p("bibliography") or p("notes"))){
      heading(numbering:none)[References]
      set text(size:10pt,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
      for item in notes{block(width:100%,[#item.value.n. #item.value.body])}
      if manual{
        if p("bibliography"){render-bib(s("bibliography"),size:10pt,leading:4pt,entry-spacing:4pt)}else if p("bib_manual"){s("bib_manual")}
        s("notes")
      }
    }
  }
  let appendix()={
    if p("appendix"){
      let a=s("appendix")
      counter(heading).update(0)
      set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
      show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);h}
      set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      if not a.at("children",default:(a,)).any(h=>h.func()==heading and h.depth==1){heading[Additional material]}
      a
    }
  }
  let supplement()={
    [#metadata("supplement")<hhr-boundary>]
    title();heading(numbering:none)[Supplementary material];part("supplement-description",[Description])
    if mode=="supplement"{appendix()}
    s("supplementary");references(after:"supplement",manual:mode=="supplement")
  }
  if mode=="title"{article();title();identity();counts();conflicts();references(manual:false)}
  else if mode=="cover"{if named{title();identity();part("cover-letter",[Cover letter]);references(manual:false)}}
  else if mode=="supplement"{supplement()}
  else{
    article();title();identity();counts();conflicts();abstract()
    body();optional();appendix()
    references()
    if mode=="complete"{if p("supplementary") or p("supplement-description"){pagebreak(weak:true);supplement()};if named and p("cover-letter"){[#metadata("cover")<hhr-boundary>];part("cover-letter",[Cover letter]);references(after:"cover",manual:false)}}
    else{if p("supplementary") or p("supplement-description"){block([Supplementary material is supplied separately.])};if named and p("cover-letter"){block([Cover letter is supplied separately.])}}
  }
}
