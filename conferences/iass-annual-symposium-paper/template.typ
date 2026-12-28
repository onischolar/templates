#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let ci=g("corresponding_author_number",d:1) - 1
  let corr=authors.at(ci,default:none)
  let corr-units=if corr==none{()}else{units(corr)}
  let other-units=authors.map(units).flatten().dedup().filter(u=>u not in corr-units)
  let display-names=g("author_display_names").split(";")
  let display-name(i,a)=if has(display-names.at(i,default:"")){display-names.at(i)}else{
    let n=a.name.split(" ")
    if n.len()>1{n.slice(0,n.len()-1).join(" ")+" "+upper(n.last())}else{upper(a.name)}
  }
  let mode=g("document_part",d:"full")
  let abstract-only=mode=="abstract"
  let complete=mode=="complete"
  let year=g("conference_year",d:"2027")
  let details=g("conference_details")
  let theme=if year=="2027"{"Past and Future of Structural Trends"}else if has(details){details}else{""}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  let header()=context{
    if here().page()>1 and not abstract-only{
      set text(size:10pt,style:"italic")
      move(dy:2.7pt,align(center,[Proceedings of IASS Annual Symposium #year#if has(theme){linebreak();theme}]))
    }
  }
  let footer()=context{
    if not abstract-only{
      if here().page()==1{
        set text(size:10pt,style:"italic")
        set par(justify:false,first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
        move(dy:-12pt,block(width:100%,{
          line(length:100%,stroke:.5pt)
          if named and authors.len()>0{[Copyright © #year by #authors.map(a=>a.name).join(", ")];linebreak()}
          [Published by the International Association for Shell and Spatial Structures (IASS) with permission.]
        }))
      }else{align(center,text(size:11pt,counter(page).display()))}
    }
  }
  set page(paper:"a4",margin:if abstract-only{(x:20mm,top:50mm,bottom:20mm)}else{(x:25mm,top:35mm,bottom:30mm)},header:header(),footer:footer(),numbering:none,header-ascent:10pt,footer-descent:15pt)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:1.65pt,spacing:7.65pt)
  set heading(numbering:"1.1.")
  show heading:it=>context{
    block(width:100%,above:11pt,below:3pt,sticky:true,{
      set par(justify:false,first-line-indent:0pt)
      set text(size:if it.level==1{12pt}else{11pt},weight:if it.level<=2{"bold"}else{"regular"},style:if it.level>=3{"italic"}else{"normal"})
      let n=if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()))+" "}else{""}
      [#n#it.body]
    })
  }
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:5):set heading(numbering:none)
  show heading.where(level:6):set heading(numbering:none)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true):set block(above:8pt,below:8pt)
  let figure-layout(p)={
    let captions={p.words;p.captions}
    if p.above{captions;align(center,p.body)}else{align(center,p.body);captions}
    if p.note!=none{block(above:.35em,align(left,text(size:.85em,p.note)))}
    p.footnotes
  }
  show:oni-figures.with(layout:figure-layout)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[: ])
  show figure.caption:set text(size:10pt,style:"normal")
  show figure.caption:set block(width:100%,sticky:true,above:5pt,below:5pt)
  show figure.caption:set align(center)
  show figure.caption:set par(justify:false,first-line-indent:0pt)
  set figure(gap:6pt)
  set table(align:left+top,inset:3pt)
  show table:set align(center)
  show table.cell:set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
  show footnote.entry:set text(size:10pt)
  if abstract-only{
    if year=="2027"{place(top+left,dx:9.7pt,dy:-124pt,image("iass-abstract-banner.png",width:447.4pt,alt:"IASS 2027 Annual Symposium, Istanbul, Past and Future of Structural Trends"))}
    else{place(top+left,dy:-115pt,block(width:100%,text(size:14pt,weight:"bold",[IASS #year#if has(theme){linebreak();theme}])) )}
    v(23pt)
  }else{
    if year=="2027"{move(dy:-28.3pt,image("iass-full-banner.png",width:100%,alt:"Proceedings of IASS 2027 Annual Symposium, Istanbul, Past and Future of Structural Trends"))}
    else{block(width:100%,height:56.8pt,align(right,text(size:12pt,style:"italic",[Proceedings of IASS Annual Symposium #year#if has(theme){linebreak();theme}])) )}
  }
  if not abstract-only{v(-5.3pt)}
  if has(meta.title){block(width:100%,below:14pt,sticky:true,align(center,text(size:16pt,weight:"bold",meta.title)))}
  if named and authors.len()>0{
    {
      set par(justify:false,first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
      block(width:100%,align(center,authors.enumerate().map(((i,a))=>[
        #display-name(i,a)#if i==ci{super("*")}
        #let marks=units(a).filter(u=>u not in corr-units).map(u=>numbering("a",other-units.position(x=>x==u)+1))
        #if marks.len()>0{super(marks.join(","))}
      ]).join(", ")))
      if corr!=none{
        v(11pt)
        for (i,u) in corr-units.enumerate(){block(width:100%,align(center,text(size:10pt,[#if i==0{text("*")}#u])))}
        if has(g("corresponding_address")){block(width:100%,align(center,text(size:10pt,g("corresponding_address"))))}
        if has(corr.at("email",default:"")){block(width:100%,align(center,text(size:10pt,corr.at("email",default:""))))}
      }
      if other-units.len()>0{
        v(16.6pt)
        for (i,u) in other-units.enumerate(){block(width:100%,align(center,text(size:10pt,[#super(numbering("a",i+1)) #u])))}
      }
    }
  }
  let ab=s("abstract")
  let moved-figures=state("iass-abstract-figures",())
  let unsupported(what)=[#h(2pt)#text(style:"italic",[(IASS requires a plain-text abstract without #what. Choose Export file → Complete manuscript to review this material.)])#h(2pt)]
  if has(ab){
    block(width:100%,above:20pt,below:3pt,sticky:true,text(size:12pt,weight:"bold",[Abstract]))
    if complete{ab}else{
      show math.equation:it=>context{
        if it.block and it.numbering!=none{counter(math.equation).update(n=>calc.max(0,n - 1))}
        unsupported("equations")
      }
      show footnote:it=>context{counter(footnote).update(n=>calc.max(0,n - 1));unsupported("footnotes")}
      if abstract-only{
        show figure:it=>context{counter(figure.where(kind:it.kind)).update(n=>calc.max(0,n - 1));unsupported("figures or tables")}
        ab
      }else{
        show parbreak: [ ]
        show figure:it=>context{
          let p=oni-parts(it)
          if p!=none{
            moved-figures.update(a=>a+(p,))
            text(style:"italic",[(This #if it.kind==table{[table]}else{[figure]} is placed after the keywords.)])
          }else{unsupported("figures or tables")}
        }
        ab
      }
    }
  }
  if meta.keywords_list.len()>0{block(width:100%,above:10pt,below:10pt,text(size:10pt,[*Keywords:* #meta.keywords_list.join(", ")]))}
  if abstract-only{
    if ("body","tables","figures","conclusion","appendix","supplementary","bibliography","bib_manual","anonymous-author-contributions","anonymous-competing-interests","anonymous-data-availability","anonymous-ai-declaration","anonymous-ethics").any(k=>has(s(k))) or (named and ("acknowledgements","funding","author-contributions","competing-interests","data-availability","ai-use","ethics").any(k=>has(s(k)))){
      block(width:100%,above:6pt,text(size:10pt,style:"italic",[The regular abstract excludes the full manuscript and references. Choose Export file → Full / extended paper to view them.]))
    }
  }else{
    if not complete{context{for p in moved-figures.get(){figure-layout(p)}}}
    let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
    s("body");s("tables");s("figures")
    if has(s("conclusion")){heading[Conclusion];s("conclusion")}
    if named{sec("acknowledgements",[Acknowledgements]);sec("funding",[Funding])}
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
          show heading.where(level:1):it=>block(width:100%,above:11pt,below:6pt,sticky:true,text(size:12pt,weight:"bold",[Appendix #letter. #it.body]))
          if cuts.len()==0{heading(level:1)[Additional material]}
          parts.slice(start,end).join()
        }
      }
    }
    sec("supplementary",[Supplementary material])
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none)[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:1.65pt,entry-spacing:1.65pt,hanging-indent:18pt)}else{s("bib_manual")}
    }
  }
}
