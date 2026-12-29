#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(table-align:left)
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:8.7pt,spacing:8.7pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:20.7pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set figure.caption(separator:[: ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:11pt)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
  set table(stroke:.5pt,inset:4pt,align:left+top)
  show table.cell:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set math.equation(numbering:"(1)")
  let graphic-alt(x)={
    if x==none{return ()}
    if x.func()==image{return (x.at("alt",default:none),)}
    let children=x.at("children",default:())
    if x.has("body"){children.push(x.body)}
    children.map(graphic-alt).flatten()
  }
  show:oni-figures.with(layout:p=>{
    oni-figure-layout(p)
    if p.kind==image{
      let vals=graphic-alt(p.body)
      if vals.len()==0 or vals.any(x=>not has(x) or x==number-text(p.title) or x=="Figure"){
        block(width:100%,above:3pt,text(size:10pt,style:"italic",[Add a distinct alternative text description for this image before submission.]))
      }
    }
  })
  let flow(x)=if has(x){x;parbreak()}
  let section(t,k)=if has(s(k)){heading(numbering:none,t);flow(s(k))}
  let f=if blind{s("funding-blind")}else{s("funding")}
  if has(f){block(width:100%,[#strong[Funding:] #f])}
  else if m("funding_status")=="none"{block(width:100%,[#strong[Funding:] The authors did not receive any funding for this research.])}
  if has(meta.title){block(width:100%,above:13.8pt,below:13.8pt,sticky:true,text(size:16pt,weight:"bold",meta.title))}
  if not blind and people.len()>0{
    heading(numbering:none)[Authors]
    for a in people{
      block(width:100%,sticky:true,strong(a.name))
      let aff=a.at("affiliation_list",default:()).map(x=>x.name).filter(has)
      if aff.len()>0{block(width:100%,aff.join("; "))}
      if has(a.at("present_address",default:"")){block(width:100%,[Present address: #a.present_address])}
      if has(a.at("email",default:"")){block(width:100%,[#if a.at("corresponding",default:false){[Corresponding author: ]}#a.email])}
    }
    section([Short biographies],"author-biography")
  }
  section([Abstract],"abstract")
  if has(m("teaser")){block(width:100%,[#strong[Teaser:] #m("teaser")])}
  if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
  section([Publication fractions],if blind{"publication-fractions-blind"}else{"publication-fractions"})
  let b=s("body")
  let pieces=if not has(b){()}else if b.has("children"){b.children}else{(b,)}
  if has(s("introduction")){
    let first=pieces.position(x=>x.func()==heading)
    if first!=none and number-text(pieces.at(first).body).match(regex("(?i)^introduction$"))!=none{
      pieces.insert(first+1,parbreak()+s("introduction")+parbreak())
    }else{heading[Introduction];flow(s("introduction"))}
  }
  flow(pieces.join())
  if has(s("conclusion")) or has(s("conclusions")){
    heading[Conclusion]
    flow((s("conclusion"),s("conclusions")).filter(has).join(parbreak()))
  }
  flow(s("figures"))
  flow(s("tables"))
  if has(s("appendix")){
    let x=s("appendix")
    let nodes=if x.has("children"){x.children}else{(x,)}
    let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:nodes.len())
      counter(heading).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:20.7pt,below:8.7pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading[Appendix]}
        nodes.slice(start,stop).join()
      }
    }
  }
  let ai=if blind{s("ai-declaration-blind")}else{s("ai-declaration")}
  if (not blind and has(s("acknowledgements"))) or has(ai){
    heading(numbering:none)[Acknowledgements]
    if not blind{flow(s("acknowledgements"))}
    if has(ai){block([#strong[AI use disclosure:] #ai])}
  }
  section([Conflict of interest],if blind{"conflict-of-interest-blind"}else{"conflict-of-interest"})
  section([Data availability],if blind{"data-availability-blind"}else{"data-availability"})
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:.5in)}
    else{flow(s("bib_manual"))}
  }
  section([Supplementary material],"supplementary")
  section([Supplementary captions],"supplementary-caption")
}
