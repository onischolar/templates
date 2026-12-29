#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults.with(continued:(i,last)=>if i > 0{block({[（续）];v(4pt)})},repeat-caption:true)
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(left:26mm,right:26mm,top:25mm,bottom:25mm),columns:2,numbering:"1",number-align:bottom+center)
  set columns(gutter:8mm)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.5pt,spacing:5.5pt,justify:true)
  set footnote(numbering:n=>if n <= 50{numbering("①",n)}else{[(#n)]})
  set footnote.entry(separator:line(length:35mm,stroke:.5pt),clearance:8pt,gap:4pt)
  show footnote.entry:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show footnote.entry:it=>{show super:x=>x.body;it}
  let row(c,face:zh-serif,size:10.5pt,weight:"regular",pos:left,space:5pt,sticky:false)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:pos==left)
      align(pos,c)
    })
  }
  let front={
    row(meta.title,face:zh-sans,size:21pt,weight:"regular",pos:center,space:12pt,sticky:true)
    if people.len()>0{
      row(people.map(a=>a.name).join("　"),size:12pt,pos:center,space:5pt)
      let units=people.map(a=>a.at("affiliation_list",default:()).map(u=>u.name)).flatten().dedup().filter(has)
      if units.len()>0{row(units.join("；"),size:10pt,pos:center,space:5pt)}
    }
    if has(s("abstract")){row([#text(font:zh-strong)[摘　要：]#s("abstract")],face:zh-kai)}
    if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],face:zh-kai)}
    if has(m("clc")) or has(m("document_code")){
      row([#if has(m("clc")){[中图分类号：#m("clc")]}#h(2em)#if has(m("document_code")){[文献标识码：#m("document_code")]}],size:10pt)
    }
  }
  context {
    if measure(front,width:158mm).height < 175mm{
      place(top,scope:"parent",float:true,clearance:8pt,front)
    }else{
      set page(columns:1)
      front
      pagebreak(weak:true)
    }
  }
  let funding=if not meta.is_blind and has(m("funding")){row([[基金项目] #m("funding")],size:9pt)}else{none}
  if has(funding){
    context{
      if measure(funding,width:158mm).height < 75pt{
        place(bottom,scope:"parent",float:true,clearance:6pt,funding)
      }
    }
  }
  set heading(numbering:(..v)=>{
    let ns=v.pos()
    numbering(("一、","（一）","1.","（1）").at(calc.min(ns.len() - 1,3)),ns.last())
  })
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:1):set text(size:11.5pt)
  show heading.where(level:1):set align(center)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:7pt,below:7pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(font:zh-serif,size:9pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    align(center,c)
    if c.position==top{v(4pt)}
  })
  set table(align:center+top)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  s("body")
  if has(s("appendix")){{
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
  if has(s("notes")){s("notes")}
  let manual=s("bib_manual")
  if has(manual) or has(s("bibliography")){
    row([【参考文献】],face:zh-strong,weight:"bold",pos:center,space:6pt,sticky:true)
    render-bib(s("bibliography"),size:9pt,leading:5pt,entry-spacing:5pt)
  }
  if has(funding){
    context{
      if measure(funding,width:158mm).height >= 75pt{funding}
    }
  }
  if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    let end={
      row(m("title_en"),face:latin-serif,size:14pt,weight:"bold",pos:center,space:8pt,sticky:true)
      let names-en=people.map(a=>a.at("name_en",default:"")).filter(has)
      if names-en.len()>0{row(names-en.join(", "),face:latin-serif,size:10.5pt,pos:center,space:5pt)}
      if has(s("abstract-en")){row([#strong[Abstract:] #s("abstract-en")],face:latin-serif)}
      if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],face:latin-serif)}
    }
    set page(columns:1)
    end
  }
}
