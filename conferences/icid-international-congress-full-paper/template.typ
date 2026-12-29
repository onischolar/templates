#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib,oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],(),[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let sans=("Arial",)+latin-sans
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:(x:3.8cm,y:3cm),numbering:"1",number-align:center+bottom,header:none,footer-descent:24pt)
  set text(font:sans,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:1.5pt,spacing:13pt)
  set heading(numbering:none)
  show heading:it=>block(width:100%,above:15pt,below:9pt,sticky:true,{
    set par(justify:false,first-line-indent:0pt)
    align(if it.level==1{center}else{left},text(size:10pt,weight:"bold",if it.level==1{upper(it.body)}else{it.body}))
  })
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true):set block(above:15pt,below:15pt)
  show:oni-figures
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:it=>context{
    block(width:100%,above:6pt,below:6pt,sticky:true,{
      set text(font:sans,size:10pt)
      set par(first-line-indent:0pt,justify:false,leading:1.5pt,spacing:1.5pt)
      align(center,[#if it.numbering!=none{strong([#it.supplement #it.counter.display(it.numbering)#it.separator])}#it.body])
    })
  }
  set figure(gap:7pt)
  set table(align:left+top,inset:3pt)
  show table:set align(center)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set footnote.entry(separator:line(length:4cm,stroke:.5pt),clearance:8pt,gap:3pt)
  show footnote.entry:set text(font:sans,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.2pt,spacing:1.2pt)
  if has(meta.title){block(width:100%,below:9pt,sticky:true,align(center,par(justify: false, first-line-indent: 0pt, text(size:12pt,weight:"bold",upper(meta.title)))))}
  if has(g("title_fr")){block(width:100%,below:9pt,sticky:true,align(center,text(size:12pt,lang:"fr",upper(g("title_fr")))))}
  if authors.len()>0{
    block(width:100%,below:36pt,{
      set par(first-line-indent:0pt,justify:false)
      align(center,{
        for (i,a) in authors.enumerate(){
          if i>0{[, ]}
          a.name
          let aff=units(a)
          let email=a.at("email",default:"")
          if aff.len()>0 or has(email){footnote([#aff.join(", ")#if has(email){[#if aff.len()>0{[, ]}E-mail: #email]}])}
        }
      })
    })
  }
  if has(s("abstract")){
    block(width:100%,above:6pt,below:9pt,sticky:true,align(center,text(size:10pt,weight:"bold",[ABSTRACT])))
    s("abstract")
  }
  if meta.keywords_list.len()>0{block(width:100%,above:7pt,below:7pt,[*Keywords:* #meta.keywords_list.join(", ")])}
  if has(s("abstract-other")){
    block(width:100%,above:9pt,below:9pt,sticky:true,align(center,text(size:10pt,weight:"bold",[RÉSUMÉ])))
    {set text(lang:"fr");s("abstract-other")}
  }
  s("body");s("tables");s("figures")
  let sec(k,l)=if has(s(k)){heading(level:1,numbering:none,l);s(k)}
  if has(s("conclusion")){heading(level:1)[Conclusions];s("conclusion")}
  if named{sec("acknowledgements",[Acknowledgments]);sec("funding",[Funding])}
  sec(if named{"author-contributions"}else{"anonymous-author-contributions"},[Author contributions])
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},[Competing interests])
  sec(if named{"ethics"}else{"anonymous-ethics"},[Ethics])
  sec(if named{"data-availability"}else{"anonymous-data-availability"},[Data availability])
  sec(if named{"ai-use"}else{"anonymous-ai-declaration"},[AI use])
  if has(s("appendix")){
    let mat=s("appendix")
    let parts=mat.at("children",default:(mat,))
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
      let letter=numbering("A",i+1)
      counter(math.equation).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:[Appendix])
        show heading.where(level:1):set heading(numbering:n=>letter)
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show heading.where(level:1):it=>block(width:100%,above:12pt,below:4pt,sticky:true,align(center,text(size:10pt,weight:"bold",[Appendix #letter. #it.body])))
        if cuts.len()==0{heading(level:1)[Additional material]}
        parts.slice(start,end).join()
      }
    }
  }
  sec("supplementary",[Supplementary material])
  let entries=slots.at("bib_entries",default:())
  let languages=(zh:"Chinese",fr:"French",pt:"Portuguese",es:"Spanish",de:"German",it:"Italian",ja:"Japanese",ko:"Korean",ru:"Russian",ar:"Arabic",tr:"Turkish",nl:"Dutch",pl:"Polish",id:"Indonesian",vi:"Vietnamese",th:"Thai")
  if entries.len()>0 or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bib_manual")){render-bib(s("bib_manual"),size:10pt,leading:1.5pt,entry-spacing:1.5pt)}
    if entries.len()>0{
      let marked=entries.map(e=>{
        let lang=e.at("lang",default:"en")
        if lang in ("en","",none){e}else{e+(body:[#e.body (in #languages.at(lang,default:lang))],)}
      })
      render-bib(oni-bib-default(mode:"hanging",entries:marked,hanging-indent:14pt),size:10pt,leading:1.5pt,entry-spacing:1.5pt)
    }
  }
}
