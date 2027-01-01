#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:.5in))
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let typ=g("article_type",d:"article")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  let lead=15.6pt
  let corr=authors.filter(a=>a.at("corresponding",default:false))
  if corr.len()==0{let c=authors.find(a=>has(a.at("email",default:"")));if c!=none{corr=(c,)}}
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"CA",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set par.line(numbering:if g("line_numbers",d:true) and mode in ("main","complete","text"){ "1" }else{none},numbering-scope:"document")
  show par.line:set text(size:9pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):upper
  show heading.where(level:2):set align(center)
  show heading.where(level:2):set text(style:"normal")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):h=>emph([#h.body: ])
  show heading.where(level:5):h=>emph([#h.body: ])
  set footnote(numbering:"1")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption:c=>block(width:100%,sticky:true,align(left,[
    #if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);[ ]}
    #c.body
  ]))
  set table(align:left+top,inset:(x:4pt,y:4pt),stroke:(_,y)=>if y==0{(top:.9pt,bottom:.5pt)})
  show table:set text(size:9pt)
  show table.cell:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show footnote.entry:e=>context{if not query(<atlgeo-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("atlgeo-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        counter(footnote).update(n=>n - 1)
        context{
          let n=tc.get().first()
          let mark=numbering("a",n)
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<atlgeo-table-note>#super(mark)]
        }
      }
      body
    }
    context{
      let entries=query(<atlgeo-table-note>).map(m=>m.value).filter(e=>e.owner==owner)
      for e in entries{block(width:100%,above:3pt,[#super(e.mark) #e.body])}
    }
  }
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let key(k)=if named and available(k){k}else{k+"-blind"}
  let title()=block(width:100%,sticky:true,align(center,text(size:16pt,weight:"bold",meta.title)))
  let title-page()={
    title()
    if named{
      let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      let orgs=authors.map(units).flatten().dedup()
      if authors.len()>0{block(width:100%,align(center,authors.map(a=>{
        let mark=units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(",")+(if a in corr{"*"}else{""})
        [#a.name#if mark!=""{super(mark)}#if has(a.at("present_address",default:"")){footnote(numbering:n=>numbering("*",n+1),[Present address: #a.present_address])}#if has(a.at("note",default:"")){footnote(a.note)}]
      }).join([, ],last:[ and ])))}
      for (i,u) in orgs.enumerate(){block([#super(str(i+1)) #u])}
      for a in authors{
        let ds=("department","location","address","email","orcid").map(k=>a.at(k,default:"")).filter(has)
        if ds.len()>0{block([#if a in corr{[Corresponding author: ]}#a.name: #ds.join("; ")])}
      }
      sect("Contact details","contact-details");sect("Author note","author-note")
    }
  }
  let abs()={
    if available("abstract") or available("abstract-translated"){
      if typ=="discussion" and mode!="complete"{block([Discussion and reply do not require abstracts; supplied abstract is retained in the complete copy.])}
      else{
        sect("Abstract","abstract");sect("French abstract (Résumé)","abstract-translated")
        if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
      }
    }else if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let back-matter()={
    if named{sect("Acknowledgments","acknowledgements");sect("Funding","funding")}
    sect("Data availability",key("data-availability"));sect("AI use declaration",key("ai-declaration"))
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:0pt,hanging-indent:.25in)}else{s("bib_manual")}
  }
  let source()={oni-run-in-headings(s("body"),levels:(4,5));s("figures");s("tables")}
  let appendix()=if available("appendix"){
    let bits=s("appendix").at("children",default:(s("appendix"),))
    let cuts=range(bits.len()).filter(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=cuts.at(i+1,default:bits.len())
      counter(heading).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show figure.where(kind:table):set figure(numbering:n=>letter+str(n));set math.equation(numbering:n=>"("+letter+str(n)+")")
        show heading.where(level:1):it=>block(width:100%,sticky:true,[Appendix #letter. #it.body])
        if cuts.len()==0{heading(level:1,[Appendix])}
        oni-run-in-headings(bits.slice(start,end).join(),levels:(4,5))
      }
    }
  }
  let only-art(input)={
    if not has(input){return}
    for x in input.at("children",default:(input,)){
      let child=x.at("child",default:none)
      if x.func() in (figure,table,(context none).func()) or (child!=none and child.func()==(context none).func()){x}
    }
  }
  let art-source()={for k in ("body","figures","tables"){only-art(s(k))}}
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body,source-only:false)={
    show figure:f=>context{
      if f.kind==image or f.kind==table{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        let original=if p==none{f.body}else{p.body};let alts=graphic-alt(original).filter(has);let alt=if alts.len()>0{alts.join("; ")}else{f.at("alt",default:none)}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:title,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:alt))<atlgeo-art>])
        if not source-only{
          block(width:100%,if mode=="text"{[#f.supplement #if n!=none{n} is supplied as a separate file.]}else{[#f.supplement #if n!=none{n} is supplied at the end of the manuscript.]})
        }
      }else if not source-only{f}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<atlgeo-art>]);if not source-only{block(if mode=="text"{[Table is supplied separately.]}else{[Table is supplied after the text.]})}}
    if source-only{
      set heading(outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:none
      show footnote.entry:none
      pdf.artifact(body)
    }else{body}
  }
  let captions()=context{
    let rec=query(<atlgeo-art>).map(m=>m.value).filter(r=>r.kind==image)
    if rec.len()>0 or available("figure-legends"){
      pagebreak(weak:true);heading(numbering:none)[Figure captions]
      set par(spacing:0pt)
      for r in rec{
        if r.title!=none{block([#r.supplement #if r.n!=none{r.n}. #r.title])}
        let cap=if r.title==none{""}else{number-text(r.title)}
        if has(r.alt) and r.alt!=cap{block([*Alt text:* #r.alt])}
      }
      s("figure-legends")
    }
  }
  let art(kind)=context{
    for (i,r) in query(<atlgeo-art>).map(m=>m.value).filter(r=>r.kind==kind).enumerate(){
      if i>0{pagebreak(weak:true)}
      if r.n!=none{block(width:100%,sticky:true,[#strong([#r.supplement #r.n.]) #if r.title!=none and (kind==table or mode=="figures"){r.title}])}
      if r.kind==table{table-body(r.body)}else{r.body}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      {show footnote:f=>f.body;r.footnotes}
    }
  }
  let supplement()={
    heading(numbering:none)[Supplementary material]
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    s("supplement");sect("Supplementary file captions","supplementary-caption")
  }
  if mode=="reviewers"{if named{title();sect("Potential reviewers","recommended-reviewers");sect("Comments to the editor","editor-comments")};return}
  if mode=="supplement"{title();supplement();return}
  if mode in ("figures","tables"){
    {show footnote.entry:none;capture({art-source();appendix()},source-only:true)}
    art(if mode=="figures"{image}else{table});if mode=="tables"{sect("Additional table notes","table-legends")};return
  }
  title-page();pagebreak(weak:true);abs()
  capture(source());sect("Notes","notes");back-matter()
  if available("bibliography") or available("bib_manual"){pagebreak(weak:true);refs()}
  if available("appendix"){pagebreak(weak:true);capture(appendix())}
  captions()
  if mode!="text"{
    context{
      let rec=query(<atlgeo-art>).map(m=>m.value)
      if rec.any(r=>r.kind==image){pagebreak(weak:true);art(image)}
      if rec.any(r=>r.kind==table){pagebreak(weak:true);art(table)}
    }
    sect("Additional table notes","table-legends")
  }else if available("table-legends"){block([Table notes are retained with the separate table file.])}
  if available("supplement") or available("supplementary-caption"){
    if mode=="complete"{pagebreak(weak:true);supplement()}else{block([Supplementary material is submitted separately for the data repository.])}
  }
  if named and ("recommended-reviewers","editor-comments").any(available){
    if mode=="complete"{pagebreak(weak:true);sect("Potential reviewers","recommended-reviewers");sect("Comments to the editor","editor-comments")}
    else{block([Reviewer suggestions and editor comments accompany the submission separately.])}
  }
}
