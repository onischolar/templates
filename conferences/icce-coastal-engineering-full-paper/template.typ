#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],(),[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  let serif=("Times New Roman",)+latin-serif
  let sans=("Arial",)+latin-sans
  let year=g("conference_year",d:"2026")
  let running()=context{
    let p=here().page()
    if p>1{
      set text(font:serif,size:10pt,weight:"bold",style:"italic")
      move(dy:-3.1pt,block(width:100%,{
        align(center,[COASTAL ENGINEERING PROCEEDINGS #year])
        place(top+(if calc.odd(p){right}else{left}),text(weight:"regular",style:"normal",str(p)))
      }))
    }
  }
  let footer()=context{if here().page()==1{block(width:100%,align(center,text(font:serif,size:10pt,counter(page).display())))}}
  set page(paper:"a4",margin:(x:90pt,top:94.5pt,bottom:88.2pt),header:running(),footer:footer(),numbering:none,header-ascent:10pt,footer-descent:4pt)
  set text(font:serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:17.3pt,all:true),leading:1.55pt,spacing:1.55pt)
  set heading(numbering:none)
  show heading:it=>{
    let l=it.level
    if l==3{
      text(font:serif,size:10pt,weight:"bold",it.body)
    }else{
      block(width:100%,above:if l==1{12pt}else{6pt},below:2pt,sticky:true,{
        set par(first-line-indent:0pt,justify:false)
        text(font:if l<=2{sans}else{serif},size:if l<=2{9pt}else{10pt},weight:"bold",if l==1{upper(it.body)}else{it.body})
      })
    }
  }
  set math.equation(numbering:"(1)",supplement:[Eq.])
  show math.equation.where(block:true):set block(above:8pt,below:8pt)
  let figure-layout(p)={
    let captions={p.words;p.captions}
    if p.above{captions;align(center,p.body)}else{align(center,p.body);captions}
    if p.note!=none{block(width:100%,above:3pt,below:6pt,align(left,text(size:.85em,p.note)))}
    p.footnotes
  }
  show:oni-figures.with(layout:figure-layout)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:it=>context{
    block(width:100%,above:5pt,below:5pt,sticky:true,{
      set text(font:sans,size:8pt,weight:"bold")
      set par(first-line-indent:0pt,justify:false,leading:1.2pt)
      align(if it.kind==table{center}else{left},[#if it.numbering!=none{[#it.supplement #it.counter.display(it.numbering)#it.separator]}#it.body])
    })
  }
  show table:set text(font:sans,size:8pt)
  show table:set align(center)
  set table(align:left+top,inset:(x:4pt,y:2pt))
  show table.cell:set par(first-line-indent:0pt,leading:1.2pt,spacing:1.2pt)
  show footnote.entry:set text(font:sans,size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.2pt,spacing:1.2pt)
  if has(meta.title){block(width:100%,below:18pt,sticky:true,align(center,text(font:sans,size:10pt,weight:"bold",upper(meta.title))))}
  let addresses(a)=if units(a).len()>0{units(a)}else if has(a.at("email",default:"")){(a.at("email",default:""),)}else{()}
  let unique=authors.map(addresses).flatten().dedup()
  if authors.len()>0{
    block(width:100%,below:12pt,{
      set par(first-line-indent:0pt,justify:false)
      align(center,{
        for (i,a) in authors.enumerate(){
          if i>0{if i==authors.len()-1{[ and ]}else{[, ]}}
          a.name
          for u in addresses(a){
            let n=unique.position(x=>x==u)+1
            if not authors.slice(0,i).map(addresses).flatten().contains(u){
              let emails=authors.filter(a=>addresses(a).contains(u)).map(a=>a.at("email",default:"")).filter(x=>has(x) and x!=u).dedup()
              footnote([#u#if emails.len()>0{[, #emails.join(", ")]}])
            }else{super(str(n))}
          }
        }
      })
    })
  }
  if has(s("abstract")){
    block(width:100%,inset:(x:18pt),above:6pt,below:6pt,{
      set text(size:8pt)
      set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
      show parbreak:[ ]
      s("abstract")
    })
  }
  if meta.keywords_list.len()>0{
    block(width:100%,inset:(x:18pt),above:6pt,below:12pt,text(size:8pt,style:"italic",[Keywords: #meta.keywords_list.join("; ")]))
  }
  if has(s("body")){oni-run-in-headings(s("body"),levels:(3,))}
  s("tables");s("figures")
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
        set math.equation(numbering:n=>[(#numbering("A-1",i+1,n))])
        show figure.where(kind:table):set figure(numbering:n=>numbering("A-1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A-1",i+1,n))
        show heading.where(level:1):it=>block(width:100%,above:12pt,below:4pt,sticky:true,text(size:9pt,weight:"bold",[Appendix #letter. #it.body]))
        if cuts.len()==0{heading(level:1)[Additional material]}
        parts.slice(start,end).join()
      }
    }
  }
  sec("supplementary",[Supplementary material])
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(level:1,numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:1.5pt,entry-spacing:1.5pt,hanging-indent:18pt)}else{s("bib_manual")}
  }
}
