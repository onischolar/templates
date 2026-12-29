#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:0.5in,right:0.5in))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:6pt)
  show figure.caption:set par(leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set text(size:11pt)
  show figure.caption.where(position:top):set block(sticky:true,below:4pt)
  set table(inset:4pt,align:left+top)
  show table.cell:set par(leading:5pt,spacing:5pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:4pt,spacing:4pt)
  let section(label,key)=if has(s(key)){heading(numbering:none,label);s(key)}
  let title()=if has(meta.title){
    block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))
  }
  let ident()=if named{
    set par(leading:6pt,spacing:6pt)
    for a in people{
      block(strong(a.name))
      for u in a.at("affiliation_list",default:()){
        let unit=if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}
        if has(unit){block(unit)}
      }
      for k in ("address","email","phone"){
        if has(a.at(k,default:"")){block(a.at(k))}
      }
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    section("Contact details","contact-details")
    section("Author note","author-note")
    section("Author biographies","biography")
    section("Acknowledgments","acknowledgements")
    section("Funding","funding")
    section("Author contributions","author-contributions")
    section("Disclosure of interest",if has(s("conflicts")){"conflicts"}else{"conflicts-blind"})
  }
  let declarations()={
    section("Ethics statement",if named{"ethics"}else{"ethics-blind"})
    section("Data availability",if named{"data-availability"}else{"data-availability-blind"})
    section("AI disclosure",if named{"ai-declaration"}else{"ai-declaration-blind"})
    if not named{section("Disclosure of interest","conflicts-blind")}
  }
  let refs()=if has(s("bibliography")){
    heading(numbering:none)[References]
    render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0.5in)
  }
  let appendix()={
    let material=s("appendix")
    if not has(material){return}
    let nodes=material.at("children",default:(material,))
    let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let finish=if cuts.len()==0{nodes.len()}else{cuts.at(i+1,default:nodes.len())}
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{letter}else{letter+"."+ns.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading(level:1)[Appendix]}
        nodes.slice(start,finish).join()
      }
    }
  }
  if mode=="title"{title();ident()}
  else if mode=="supplement"{heading(numbering:none)[Supplementary material];s("supplement");refs()}
  else{
    title()
    if named{ident()}
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    s("body")
    s("figures")
    s("tables")
    declarations()
    refs()
    appendix()
    if mode=="complete"{section("Supplementary material","supplement")}
  }
}
