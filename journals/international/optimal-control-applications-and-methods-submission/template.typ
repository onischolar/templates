#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let sim=g("journal_profile",d:"oca")=="sim"
  let requested=g("document_part",d:"manuscript")
  let mode=if sim and requested=="revision"{"manuscript"}else{requested}
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:5pt,spacing:8pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:15pt,below:8pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(weight:"bold",style:"normal")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:8pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:(x:4pt,y:7.8pt))
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:8pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:8pt)
  show:oni-figures
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:5pt,entry-spacing:6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    if has(g("running_title")){block([*Running title:* #g("running_title")])}
    let unit(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let affs=people.map(unit).flatten().dedup()
    if people.len()>0{
      block(width:100%,align(center,people.map(a=>[#strong(a.name)#if unit(a).len()>0{super(unit(a).map(u=>str(affs.position(v=>v==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]).join([, ])))
      for (i,u) in affs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
      for a in people{
        let vals=("address","email","phone","orcid","note").map(k=>a.at(k,default:"")).filter(has)
        if vals.len()>0{block(width:100%,[#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}: #vals.join("; ")])}
      }
    }
    if has(g("corresponding_fax")){block([*Fax:* #g("corresponding_fax")])}
    section("Contact details","contact-details")
  }
  let keywords()=if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  let abstract()={
    let parts=(("abstract-introduction","Introduction"),("abstract-methods","Methods"),("abstract-results","Results"),("abstract-conclusions","Conclusion"))
    if present("abstract") or parts.any(x=>present(x.first())){
      heading(numbering:none)[Abstract]
      if present("abstract"){s("abstract");parbreak()}
      for (k,label) in parts{if present(k){block([*#label:* #s(k)]);parbreak()}}
    }
    keywords()
    section("Practitioner Points","practitioner-points")
  }
  let declarations()={
    let chosen(k)=if named and present(k){k}else{k+"-blind"}
    let required(t,k)={
      heading(numbering:none,t)
      if present(chosen(k)){s(chosen(k));parbreak()}
    }
    required("Conflicts of Interest","conflicts")
    section("Author contributions",chosen("author-contributions"))
    section("Ethics",chosen("ethics"))
    required("Data availability statement","data-availability")
    if not sim{section("Declaration of generative AI and AI-assisted technologies in the manuscript preparation process",chosen("ai-declaration"))}
  }
  let front-private()=if named{section("Acknowledgements","acknowledgements");section("Funding","funding")}
  let appendix()={
    let material=s("appendix")
    if not has(material){return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      if mode not in ("figures","tables","legends") or i>0{pagebreak(weak:true)}
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:23.6pt,below:15.6pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body, source-only:false, tables:false, images:true, inline:false)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=graphic-alt(original).filter(has)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<submission-art>])
        if inline{f}
        else if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[Table #n #if mode=="revision"{[is supplied separately.]}else{[is collected at the end of the manuscript.]}]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Figure #n is supplied separately.]))}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none))<submission-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[An unnumbered table #if mode=="revision"{[is supplied separately.]}else{[is collected at the end of the manuscript.]}]))}
      ])
      if source-only{
        show text:none
        show raw:none
        show quote:q=>q.body
        show line:none
        show heading:none
        show ref:none
        show math.equation:none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
        pdf.artifact(body)
      }else{body}
    }else{body}
  }
  let deferred(kind, artwork:false, captions:true)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    
    if kind==image and not artwork and rows.len()>0 {if mode!="legends"{pagebreak(weak:true)};heading(numbering:none)[Figure legends]}
    for (i,r) in rows.enumerate(){
      if (kind==table and ((i==0 and mode!="tables") or i>0)) or (artwork and i>0){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#strong[#r.supplement #r.n.] #if r.title!=none{r.title}])}
      if kind==table{caption;r.body}else if artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if has(r.alt){r.alt}else{"Figure"})
          if not captions and r.n!=none{block(width:100%,align(center,[#strong[#r.supplement #r.n]]))}
          oni-figure(r.body,kind:image,caption:if captions{r.title}else{none})
        }
      }else{caption}
      if not artwork or captions {
        if r.translated!=none{block(r.translated)}
        if r.note!=none{block(r.note)}
        if r.footnotes!=none{r.footnotes}
      }
    }
  }
  let plain(t)={
    if t.func()==text{t.text}else if t.has("children"){t.children.map(x=>plain(x)).join()}else if t.has("body"){plain(t.body)}else{""}
  }
  let main-text()={
    let body=s("body")
    let ai=s(if named and present("ai-declaration"){"ai-declaration"}else{"ai-declaration-blind"})
    if sim and has(ai){
      let nodes=if body==none{()}else if body.has("children"){body.children}else{(body,)}
      let methods=("method","methods","methodology","materials and methods","methods and materials","experimental","experimental section","experimental methods","research methods","research methodology","statistical methods","patients and methods")
      let start=nodes.position(n=>n.func()==heading and n.depth==1 and lower(plain(n.body)) in methods)
      if start==none{oni-run-in-headings(body,levels:(4,5,6,7,8,9));heading(numbering:none)[Experimental: AI tools];ai}
      else{
        let following=range(start+1,nodes.len()).find(i=>nodes.at(i).func()==heading and nodes.at(i).depth==1)
        let end=if following==none{nodes.len()}else{following}
        let combined=nodes.slice(0,end)+ (parbreak(),ai,parbreak()) + nodes.slice(end)
        oni-run-in-headings(combined.join(),levels:(4,5,6,7,8,9))
      }
    }else{oni-run-in-headings(body,levels:(4,5,6,7,8,9))}
    s("figures");s("tables")
  }
  if mode=="title"{
    title();identity();front-private();if named{section("Author note","author-note")}
  }else if mode=="novelty"{title(t:[Novelty statement]);title();s("novelty")}
  else if mode in ("figures","tables","legends"){
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<submission-source-footnote>).any(m=>m.value==e.note.location()){e}}
    if mode!="legends"{title(t:if mode=="tables"{[Separate tables]}else{[Separate artwork]})}
    capture({main-text();appendix()},source-only:true,tables:mode=="tables",images:mode!="tables")
    if mode=="tables"{deferred(table)}
    else{deferred(image,artwork:mode=="figures");if mode=="legends"{section("Figure legends","figure-legends")}}
  }else if mode=="supplement"{title(t:[Supplementary material]);section("Supplementary material","supplement");refs()}
  else{
    title();identity();front-private()
    if named{section("Author note","author-note")}
    counter(footnote).update(0)
    abstract()
    counter(heading).update(0)
    if mode in ("manuscript","revision"){capture({main-text();appendix()},tables:true)}
    else{capture({main-text();appendix()},inline:true)}
    declarations()
    refs()
    if mode=="manuscript"{deferred(table)}
    deferred(image)
    if present("novelty"){
      if mode=="complete"{section("Novelty statement","novelty")}
      else{notice("The novelty statement is supplied separately.","创新性说明另交。","創新性說明另交。")}
    }
    section("Figure legends","figure-legends")
    if present("supplement"){
      if mode=="complete"{section("Supplementary material","supplement")}
      else{notice("Supplementary material is supplied separately.","补充材料另交。","補充材料另交。")}
    }
  }
}
