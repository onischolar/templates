#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind and true
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:23.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(style:"normal")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:(x:4pt,y:7.8pt))
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show:oni-figures
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let alt-line(body,caption)={
    let values=graphic-alt(body)
    let cap=if caption==none{""}else{number-text(caption)}
    let missing(x)=x==none or x=="" or x==cap
    let supplied=values.filter(x=>not missing(x)).dedup()
    if supplied.len()>0{block([#strong[Alt text:] #supplied.join("; ")])}
    if values.len()==0 or values.any(missing){block([#strong[Alt text:] Add a description of this image for accessibility.])}
  }
  let appendix()={
    let material=s("appendix")
    if not has(material){return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:23.6pt,below:15.6pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        show figure.where(kind:image):f=>{f;alt-line(f.body,if f.caption==none{none}else{f.caption.body})}
        pieces.slice(start,end).join()
      }
    }
  }
  let capture(body)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if f.kind in (image,table){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=graphic-alt(original).filter(has)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<submission-art>])
        {
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert Table #n here — table follows References.\]]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Insert Figure #n here — figure follows References.]))}
        }
      }else {f}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none))<submission-art>
      #block(width:100%,above:6pt,below:6pt,align(center,[Insert table here.]))
    ])
    body
  }
  let deferred(kind, artwork:true)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    
    
    for (i,r) in rows.enumerate(){
      pagebreak(weak:true)
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#r.supplement #r.n#if r.title!=none{linebreak();emph(r.title)}])}
      if kind==table{caption;r.body}else if artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if has(r.alt){r.alt}else{"Figure"})
          oni-figure(r.body,kind:image,caption:r.title)
        }
      }else{caption}
      if kind==image{alt-line(r.body,r.title)}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      block(width:100%,align(center,[#a.name#if has(a.at("degree",default:"")){[, #a.degree]}#if units.len()>0{linebreak();units.join("; ")}]))
    }
    if people.len()>0 or ("funding","acknowledgements","author-note","conflicts").any(present){
      heading(numbering:none)[Author Note]
      for a in people{
        if a.at("corresponding",default:false){
          block([Correspondence: #a.name#for v in (a.at("address",default:""),a.at("phone",default:""),a.at("email",default:"")){if has(v){linebreak();v}}])
        }
        if has(a.at("present_address",default:"")){block([#(a.name): #a.present_address])}
      }
      section("Funding","funding")
      section("Acknowledgments","acknowledgements")
      section("Author note","author-note")
      section("Conflict of interest","conflicts")
    }
  }
  let has-title-page=named and (people.len()>0 or ("funding","acknowledgements","author-note","conflicts").any(present))
  if has-title-page{title();identity()}else if not present("abstract") and not present("body"){title()}
  if present("abstract") or meta.keywords_list.len()>0{
    if has-title-page{pagebreak(weak:true)}else{title()}
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  if present("body"){
    pagebreak(weak:true)
    title()
  }
  capture({s("body");s("tables");s("figures")})
  if named{
    section("Data availability statement","data-availability")
    section("Anonymous data availability statement","data-availability-blind")
  }
  else{section("Data availability statement","data-availability-blind")}
  if present("bibliography") or present("bib_manual"){pagebreak(weak:true);refs()}
  deferred(table)
  deferred(image)
  appendix()
  section("Supplementary material","supplement")
}
