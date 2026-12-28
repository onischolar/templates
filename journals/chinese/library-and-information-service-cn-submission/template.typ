#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let face=zh-serif+latin-serif
  let head=zh-sans+latin-serif
  let authors=if meta.is_blind{()}else{meta.authors}
  let au-units(a)=a.affiliation_list.map(u=>u.name).filter(x=>x!="").dedup()
  let registry=authors.map(a=>a.affiliation_list).flatten()
  let units=authors.map(au-units).flatten().dedup()
  let english-unit(u,fallback)={let a=registry.find(x=>x.name==u and x.at("name_en",default:"")!="");if a==none{fallback}else{a.name_en}}
  let rank(a)=au-units(a).map(u=>str(units.position(x=>x==u)+1))
  let en-units=units.enumerate().map(((i,u))=>english-unit(u,g("affiliations_en").split(regex("[;；]")).at(i,default:"")))
  let fund=if meta.is_blind{""}else{g("funding")}
  let bio=if meta.is_blind{""}else{g("bios_zh")}
  let mid(b,size,font:head,weight:"bold")=align(center,block(width:100%,sticky:true,{
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    text(b,size:size,font:font,weight:weight)
  }))
  let field(label,b)=block(width:100%,{
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:true)
    [#strong(label)#b]
  })
  let authors-line(english:false)={
    let valid=if english{authors.filter(a=>a.at("name_en",default:"")!="")}else{authors}
    let has-units=if english{en-units.any(u=>u!="") and units.len()>1}else{units.len()>1}
    mid(valid.map(a=>box([
      #if english{a.name_en}else{a.name}
      #if has-units and rank(a).len()>0{super(rank(a).join(","))}
    ])).join([　]),11pt,font:if english{latin-serif}else{face},weight:"regular")
  }
  let affiliation-line(uu,english:false)={
    if uu.any(u=>u!=""){
      mid(uu.enumerate().map(((i,u))=>if u!=""{[
        #if uu.len()>1{super(str(i+1))}#u
      ]}).filter(x=>x!=none).join([；]),10pt,font:if english{latin-serif}else{face},weight:"regular")
    }
  }
  let abstract-text(b,english:false)={
    show regex(if english{"[\\[［](Purpose/Significance|Method/Process|Result/Conclusion|Innovation/Value|Insufficient/Improvement)[\\]］]"}else{"[\\[［](目的/意义|方法/过程|结果/结论)[\\]］]"}):h=>strong(h)
    field(if english{[Abstract: ]}else{[摘要：]},b)
  }
  set footnote.entry(indent:0pt,clearance:6pt,gap:4pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,header:none,footer:none,numbering:none)
  set text(font:face,size:11pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  mid([#meta.title#if fund!=""{footnote(numbering:_=>"*",fund)}],18pt)
  if authors.len()>0{
    v(6pt)
    authors-line()
    affiliation-line(units)
    if bio!=""{footnote(numbering:_=>[],[#strong[作者简介：]#bio])}
    if fund!="" or bio!=""{counter(footnote).update(0)}
  }
  if s("abstract")!=[]{v(8pt);abstract-text(s("abstract"))}
  if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join("；"))}
  set heading(numbering:(..d)=>{
    let ns=d.pos()
    if ns.len()<=3{numbering("1.1",..ns)}else{numbering("（1）",ns.last())}
  })
  show heading:set block(above:8pt,below:5pt,sticky:true)
  show heading:set text(font:head,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:4):set text(font:face,weight:"regular")
  set figure(gap:5pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>context{
    if f.placement==none and measure(f.body,width:300pt).height>210pt{
      block(width:100%,breakable:true,{
        if f.caption!=none{block(sticky:true,above:0pt,below:f.gap,f.caption)}
        {show block:set block(breakable:true);f.body}
      })
    }else{f}
  }
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:none,inset:(x:2.5pt,y:2.5pt),align:center)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(e=>e.func()==table.hline){
      table(columns:t.columns,table.header(table.hline(stroke:1pt),..h.children,table.hline(stroke:.5pt)),
        ..t.children.slice(1),table.hline(stroke:1pt))
    }else{t}
  }
  set math.equation(numbering:"（1）",number-align:right)
  slots.body
  if s("appendix")!=[]{{
      let ap-content=s("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
  if not meta.is_blind and s("acknowledgements")!=[]{heading(numbering:none)[致谢];s("acknowledgements")}
  if slots.bibliography!=none and slots.bibliography!=[]{
    heading(numbering:none)[参考文献/References：]
    render-bib(slots.bibliography,size:9.5pt,leading:5pt,entry-spacing:5pt)
  }
  if not meta.is_blind and g("contributions")!=""{v(7pt);field([作者贡献说明/Author contributions: ],g("contributions"))}
  if g("title_en")!="" or s("abstract-en")!=[]{
    v(12pt)
    set text(font:latin-serif,lang:"en",size:11pt)
    if g("title_en")!=""{mid(g("title_en"),15pt,font:latin-serif)}
    if authors.any(a=>a.at("name_en",default:"")!=""){
      v(5pt)
      authors-line(english:true)
      let eu=en-units
      if eu.len()==units.len(){affiliation-line(eu,english:true)}
    }
    if s("abstract-en")!=[]{v(7pt);abstract-text(s("abstract-en"),english:true)}
    if meta.at("keywords_en_list",default:()).len()>0{field([Keywords: ],meta.keywords_en_list.join("; "))}
    if not meta.is_blind{
      if g("funding_en")!=""{field("* ",g("funding_en"))}
      if g("bios_en")!=""{field(if authors.len()>1{[Authors: ]}else{[Author: ]},g("bios_en"))}
    }
  }
}
