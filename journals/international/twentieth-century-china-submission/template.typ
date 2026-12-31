#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete")
  let people=if named{meta.authors}else{()}
  let accepted=g("submission_stage",d:"initial")=="accepted"
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:zh-serif,size:12pt,lang:meta.lang_code,region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  let lead=15.6pt
  let paragraph-gap=lead
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:paragraph-gap,justify:false)
  show quote.where(block:true):set block(above:lead,below:lead)
  show quote.where(block:true):set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set block(width:100%,above:paragraph-gap,below:paragraph-gap,sticky:true)
  show heading.where(level:2):set block(above:paragraph-gap,below:paragraph-gap)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"normal",weight:"regular")
  show heading.where(level:3):set text(weight:"regular")
  show heading.where(level:4):set text(style:"normal",weight:"regular")
  show heading.where(level:5):set text(style:"normal",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show image.where(alt:none):set image(alt:"Description not supplied.")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap)
  show figure:set block(above:10pt,below:10pt)
  set table(align:(x,y)=>if y==0{center+top}else if x==0{left+top}else{right+top},inset:4pt)
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set footnote(numbering:"1")
  set footnote.entry(gap:15.6pt)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt) if mode in ("artwork","tables")
  show footnote.entry:e=>context{if not query(<submission-source-footnote>).any(x=>x.value==e.note.location()){e}}
  show:oni-figures
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:paragraph-gap,sticky:true,align(left,strong(t)))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()={
    if mode=="complete" and (present("bibliography") or present("bib_manual")){
      heading(numbering:none)[Reference checking list]
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:paragraph-gap,hanging-indent:.5in)}else{s("bib_manual")}
    }else if present("bib_manual"){heading(numbering:none)[Author-supplied references];s("bib_manual")}
  }
  let identity()=if named and people.len()>0{block(width:100%,people.map(a=>a.name).join(", "))}
  let contributor-details()=if named{
    if people.len()>0 or present("biography"){
      heading(numbering:none)[Notes on contributors]
      for a in people{
        let units=a.affiliation_list.map(u=>u.name).filter(has).dedup()
        if units.len()>0{block([#a.name — #units.join("; ")])}
        for k in ("address","orcid","present_address","note"){
          if has(a.at(k,default:"")){block([#a.name — #a.at(k)])}
        }
        if mode=="complete"{for k in ("email","phone","fax"){if has(a.at(k,default:"")){block([#a.name — #a.at(k)])}}}
      }
      s("biography")
    }
    let a=people.find(p=>p.at("corresponding",default:false) and has(p.at("email",default:"")))
    if a==none{a=people.find(p=>has(p.at("email",default:"")))}
    if a!=none{block([Correspondence: #a.name, #a.email])}
  }
  let abstract()={
    if present("abstract"){block(sticky:true,strong[Abstract]);{set text(lang:"en");s("abstract")};parbreak()}
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])}
  }
  let appendix()=if present("appendix"){ context {
    let save-h=counter(heading).get()
    let save-i=counter(figure.where(kind:image)).get()
    let save-t=counter(figure.where(kind:table)).get()
    let save-e=counter(math.equation).get()
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      h
    }
    set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
    set math.equation(numbering:n=>[(#numbering("A",calc.max(1,counter(heading).get().first()))#n)])
    let c=s("appendix")
    if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading[Appendix]}
    c;parbreak()
    counter(heading).update(save-h)
    counter(figure.where(kind:image)).update(save-i)
    counter(figure.where(kind:table)).update(save-t)
    counter(math.equation).update(save-e)
  }}
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let actual-alt(original,title)=graphic-alt(original).map(v=>if has(v) and v!=number-text(title){v}else{none})
  let capture(body, source-only:false, tables:false, images:true)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=actual-alt(original,if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title})
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.filter(has).len()>0{descriptions.filter(has).join("; ")}else{f.at("alt",default:none)},alt-values:descriptions))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[\[#"Table" #n supplied separately.\]]))}
          else{block(width:100%,above:6pt,below:6pt,align(left,[Figure #n supplied separately.]))}
        }
      }else if not source-only{f}
    }
    show image:i=>if images{
      pdf.artifact([#metadata((kind:image,n:none,body:i,title:none,translated:none,note:none,footnotes:[],supplement:"Figure",alt:i.at("alt",default:none),alt-values:()))<submission-art>])
      if not source-only{block([Uncaptioned illustration supplied separately.])}
    }else if not source-only{i}
    if tables or source-only{
      show table:t=>if tables{
        pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:"Table",alt:none,alt-values:()))<submission-art>#if not source-only{block(width:100%,above:6pt,below:6pt,align(center,[Uncaptioned table supplied separately.]))}])
      }
      if source-only{
        set heading(outlined:false,bookmarked:false)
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
        body
      }else{body}
    }else{body}
  }
  let deferred(kind, artwork:false, captions-only:false)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    if captions-only and rows.len()>0{heading(numbering:none,if kind==image{"Figure captions"}else{"Table legends"})}
    for (i,r) in rows.enumerate(){
      if not captions-only and ((kind==table and i>0) or (artwork and i>0)){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:if captions-only{lead}else{6pt},below:if captions-only{lead}else{5pt},sticky:kind==table,[#r.supplement #r.n #if r.title!=none{r.title}])}
      if captions-only{caption}else if kind==table{caption;parbreak();r.body;parbreak()}else if artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if has(r.alt){r.alt}else{number-text(r.supplement)+" "+if r.n==none{""}else{str(r.n)}})
          show figure.where(kind:image):set figure(supplement:r.supplement)
          if r.n==none{align(center,r.body)}else{oni-figure(r.body,kind:image,caption:r.title)}
          
        }
      }else{caption}
      if not (kind==image and artwork and mode in ("manuscript","complete")){if r.translated!=none{block(r.translated)};if r.note!=none{block(r.note)};if r.footnotes!=none{r.footnotes}}
    }
  }
  let body()={
    abstract()
    {
      show heading:h=>context block(width:100%,sticky:true,above:lead,below:lead,[#if accepted{[#("<"+ ("A","B","C").at(calc.min(3,h.level)-1)+">") ]}#if h.numbering!=none{[#counter(heading).display(h.numbering) ]}#h.body])
      s("body");s("tables");s("figures");appendix()
    }
  }
  if mode in ("artwork","tables"){
    let tables=mode=="tables"
    capture(body(),source-only:true,tables:tables,images:not tables)
    counter(footnote).update(0)
    if tables{deferred(table);section("Additional table legends","table-legends")}else{deferred(image,artwork:true)}
    return
  }
  if mode=="supplement"{heading(numbering:none)[Supplementary material];s("supplement");s("supplementary");return}
  title();identity()
  if mode=="complete"{body()}else{capture(body(),tables:true,images:true)}
  if named{
    if accepted or mode=="complete"{section("Acknowledgements","acknowledgements");contributor-details()}else{
      if present("acknowledgements") or present("biography") or people.len()>0{block([Acknowledgements and contributor details accompany the accepted manuscript.])}
    }
    section("Funding","funding");section("Author contributions","author-contributions")
  }
  for (k,l) in (("conflicts","Competing interests"),("ethics","Ethics"),("data-availability","Data availability"),("ai-use","AI disclosure")){section(l,if named{k}else{k+"-blind"})}
  if present("notes"){block([Additional note#footnote(s("notes"))])}
  refs()
  if mode=="complete"{section("Supplementary material","supplement");s("supplementary")}
  else if present("supplement") or present("supplementary"){block([Supplementary material is supplied separately.])}
  if named{section("Permissions","permissions")}
  if mode!="complete"{deferred(image,captions-only:true);deferred(table,captions-only:true)}
  section("Additional figure captions","figure-legends")
  section("Additional table legends","table-legends")
}
