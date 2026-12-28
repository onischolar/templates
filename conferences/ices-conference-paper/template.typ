#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let unit(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let notes=g("author_notes").split(";")
  let year=g("conference_year",d:"2027")
  let info=g("conference_name",d:"International Conference on Environmental Systems")
  let details=g("conference_details")
  let number=g("paper_number")
  let mode=g("document_part",d:"draft")
  let draft=mode=="draft"
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  let sym(n)={
    let symbols=("*","†","‡","§","¶","#")
    symbols.at(calc.rem(n - 1,6))*(calc.floor((n - 1)/6)+1)
  }
  let header()=context{
    if here().page()==1{
      move(dx:-36pt,block(width:540pt,{
        set text(font:("Times New Roman",)+latin-serif,size:9pt,top-edge:1em,bottom-edge:0pt)
        set par(justify:false,first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
        grid(columns:(1fr,auto),column-gutter:8pt,align:(left+top,right+top),
          [#info#if has(details){linebreak();details}],
          [#if has(year) or has(number){[ICES#if has(year){[-#year]}#if has(number){[-#number]}]}],
        )
      }))
    }
  }
  let footer()=context{
    set text(font:("Times New Roman",)+latin-serif,size:9pt,top-edge:1em,bottom-edge:0pt)
    set par(justify:false,first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
    if here().page()==1{
      if named and has(g("copyright_notice")){text(size:10pt,g("copyright_notice"))}
    }else{align(center,[#counter(page).display()#linebreak()#info])}
  }
  set page(paper:"us-letter",margin:1in,header:header(),header-ascent:35pt,footer:footer(),footer-descent:20pt,numbering:none,background:if draft and has(year){
    pdf.artifact(align(center+horizon,rotate(-45deg,text(font:("Times New Roman",)+latin-serif,size:80pt,fill:rgb("#e2f0d9"),year))))
  })
  set text(font:("Times New Roman",)+latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:14.4pt,all:true),leading:1.5pt,spacing:1.5pt)
  set par.line(numbering:if draft{n=>text(size:9pt,weight:"regular",str(n))}else{none},numbering-scope:"document",number-margin:left,number-clearance:14pt)
  set heading(numbering:"I.A.1")
  show heading:it=>context{
    block(width:100%,above:if it.level<=2{12pt}else{3pt},below:if it.level==1{3pt}else{0pt},sticky:true,{
      set par(justify:false,first-line-indent:0pt)
      set text(size:if it.level==1{11pt}else{10pt},weight:if it.level<=2{"bold"}else{"regular"},style:if it.level>=3{"italic"}else{"normal"})
      let n=if it.numbering!=none{counter(heading).at(it.location())}else{()}
      let label=if n.len()>0{numbering(("I","A","1").at(calc.min(it.level,3)-1),n.last())+". "}else{""}
      if it.level==1{align(center,[#label#it.body])}else{[#label#it.body]}
    })
  }
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  show heading.where(level:6):set heading(numbering:none)
  set footnote(numbering:sym)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(justify:false,first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
  show footnote.entry:set par.line(numbering:none)
  set math.equation(numbering:"(1)",supplement:[Eq.])
  show math.equation.where(block:true):set block(above:11.5pt,below:11.5pt)
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.form=="normal" and r.supplement==auto{
      link(r.target,[Eq. #numbering(e.numbering,..counter(math.equation).at(e.location()))])
    }else{r}
  }
  let alt-plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.func() in ([ ].func(),linebreak,parbreak){" "}else if c.has("children"){c.children.map(alt-plain).join("")}else if c.has("body"){alt-plain(c.body)}else{""}
  let image-alts(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alts).flatten()+image-alts(c.at("body",default:none))}
  show:oni-figures.with(layout:p=>{
    oni-figure-layout(p)
    if p.kind==image and image-alts(p.body).any(a=>a in (none,"") or a==alt-plain(p.title)){
      block(width:100%,above:4pt,text(size:9pt,style:"italic",[Please add descriptive alternative text to this figure for readers who cannot see it.]))
    }
  })
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. #h(6pt)])
  show figure.caption:set text(size:10pt,weight:"bold")
  show figure.caption:set par(justify:true,first-line-indent:0pt)
  show figure.caption:set block(width:100%,sticky:true,above:0pt,below:6pt)
  show figure.caption:set align(left)
  set figure(gap:6pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show table:set par.line(numbering:none)
  if has(meta.title){block(width:100%,below:24pt,sticky:true,align(center,text(size:18pt,weight:"bold",meta.title)))}
  if named and authors.len()>0{
    {
      set par(justify:false,first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
      for u in authors.map(unit).dedup(){
        let people=authors.enumerate().filter(((i,a))=>unit(a)==u)
        let names=people.map(((i,a))=>[
          #a.name#if has(notes.at(i,default:"")){footnote(notes.at(i))}
        ])
        block(width:100%,align(center,names.join(", ",last:" and ")))
        for f in u{block(width:100%,align(center,emph(f)))}
        v(12pt)
      }
    }
  }
  if has(s("abstract")){
    block(width:100%,above:24pt,below:24pt,pad(x:36pt,{
      set text(weight:"bold")
      set par(justify:true,first-line-indent:14.4pt,leading:1.5pt,spacing:1.5pt)
      s("abstract")
    }))
  }
  if mode=="complete" and meta.keywords_list.len()>0{block(width:100%,above:3pt,below:3pt,[Keywords: #meta.keywords_list.join("; ")])}
  if has(s("nomenclature")){heading(numbering:none)[Acronyms and Nomenclature];s("nomenclature")}
  let body=s("body")
  // Preserve the first character as text; use a large opening capital without floating it over later lines.
  if has(body){
    let parts=body.at("children",default:(body,))
    let first=parts.position(x=>x.func()==text and has(x.at("text",default:"")))
    if first!=none{
      for (i,x) in parts.enumerate(){
        if i==first{
          let value=x.text
          let initial=value.clusters().first()
          if initial.contains(regex("^\\p{L}$")){text(size:22pt,initial);value.slice(initial.len())}else{x}
        }else{x}
      }
    }else{body}
  }
  s("tables");s("figures")
  if has(s("conclusion")){heading[Conclusion];s("conclusion")}
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  let conflicts=s(if named{"competing-interests"}else{"anonymous-competing-interests"})
  let ai=s(if named{"ai-use"}else{"anonymous-ai-declaration"})
  if (named and (has(s("acknowledgements")) or has(s("funding")))) or has(conflicts) or has(ai){
    heading(numbering:none)[Acknowledgments and Disclosures]
    if named{s("acknowledgements");s("funding")}
    if has(conflicts){block(width:100%,[Competing interests: #conflicts])}
    if has(ai){block(width:100%,[AI use: #ai])}
  }
  sec(if named{"author-contributions"}else{"anonymous-author-contributions"},[Author contributions])
  sec(if named{"ethics"}else{"anonymous-ethics"},[Ethics])
  sec(if named{"data-availability"}else{"anonymous-data-availability"},[Data availability])
  sec("supplementary",[Supplementary material])
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:1.35pt,entry-spacing:1.35pt,hanging-indent:15pt)}else{s("bib_manual")}
  }
  if has(s("appendix")){
    let mat=s("appendix")
    let parts=mat.at("children",default:(mat,))
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    if cuts.len()==0{heading(numbering:none)[Appendix]}
    {
      set heading(numbering:none)
      show heading.where(level:1):it=>block(width:100%,above:12pt,below:3pt,sticky:true,align(center,text(size:11pt,weight:"bold",[Appendix#if it.body!=[Appendix]{[: #it.body]}])))
      parts.join()
    }
  }
}
