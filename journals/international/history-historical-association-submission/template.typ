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
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  let lead=15.6pt
  let paragraph-gap=lead
  set par(first-line-indent:(amount:.5in,all:false),leading:lead,spacing:paragraph-gap,justify:false)
  show quote.where(block:true):set block(above:lead,below:lead)
  show quote.where(block:true):set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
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
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:13pt,spacing:13pt,first-line-indent:0pt)
  set footnote(numbering:"1")
  set footnote.entry(gap:3pt)
  show:oni-figures
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:paragraph-gap,sticky:true,align(left,strong(t)))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()={
    if (mode=="complete" or g("bibliography_mode",d:"notes-only")=="full") and (present("bibliography") or present("bib_manual")){
      heading(numbering:none)[Bibliography]
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:paragraph-gap,hanging-indent:.5in)}else{s("bib_manual")}
    }else if present("bib_manual"){heading(numbering:none)[Bibliography];s("bib_manual")}
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      block(strong(a.name))
      for u in a.affiliation_list.map(u=>u.name).filter(has).dedup(){block(u)}
      for k in ("address","email","orcid","present_address","note"){
        if has(a.at(k,default:"")){block(if k=="present_address"{[Present address: #a.at(k)]}else{a.at(k)})}
      }
    }
  }
  let abstract()={
    if present("abstract"){block(sticky:true,strong[Abstract]);{set text(lang:"en");s("abstract")};parbreak()}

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
  let body-present=("body","tables","figures","appendix","bibliography","bib_manual","notes","supplement","supplementary").any(present)
  if mode=="metadata"{title();abstract();if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])};return}
  if mode=="complete"{title();abstract();if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])};if body-present{pagebreak(weak:true)}}
  if named{identity()}
  s("body");s("tables");s("figures");appendix()
  if named{section("Acknowledgements","acknowledgements");section("Funding","funding");section("Author contributions","author-contributions")}
  for (k,l) in (("conflicts","Competing interests"),("ethics","Ethics"),("data-availability","Data availability")){section(l,if named{k}else{k+"-blind"})}
  let ai=if named{"ai-use"}else{"ai-use-blind"}
  if present(ai){section("AI disclosure",ai)}
  if present("notes"){block([Additional note#footnote(s("notes"))])}
  section("Abbreviations","abbreviations")
  refs()
  section("Table notes","table-legends")
  section("Additional figure captions","figure-legends")
  section("Supplementary material","supplement");s("supplementary")
  if named{section("Permissions","permissions")}
}
