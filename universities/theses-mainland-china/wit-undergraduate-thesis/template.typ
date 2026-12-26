#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let paper=(paper:"a4",margin:(top:25mm,bottom:20mm,left:25mm,right:20mm))
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let title=g("title")
  set document(title:title,author:names)
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let center-line(c,fs:14pt,face:zh-sans,bold:true,below:0pt)=block(width:100%,below:below,sticky:true,{
    set text(font:face,size:fs,weight:if bold{"bold"}else{"regular"})
    set par(first-line-indent:0pt,justify:false,leading:fs/2,spacing:0pt)
    align(center,c)
  })
  page(..paper,header:none,footer:none,numbering:none,{
    v(1fr)
    center-line(title,fs:22pt)
    if g("title_en")!=""{
      v(22pt)
      center-line(g("title_en"),fs:22pt,face:latin-serif,bold:false)
    }
    v(1.3fr)
  })
  let header=block(width:100%,{
    set text(font:zh-serif,size:10.5pt)
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:0pt)
    align(center,[武汉工程大学本科毕业（设计）论文])
  })
  set heading(numbering:(..p)=>if p.pos().len()==1{[第#p.pos().first()章]}else{numbering("1.1",..p.pos())})
  show heading:it=>{
    let fs=if it.level==1{14pt}else{12pt}
    set text(size:fs,font:if it.level==1{zh-sans}else{zh-serif},weight:"bold")
    set par(first-line-indent:0pt,justify:false,leading:fs/2,spacing:fs/2)
    block(width:100%,sticky:true,above:fs/2,below:6pt,if it.level==1{align(center,it)}else{it})
  }
  set page(..paper,header:header,numbering:"I",number-align:center+bottom)
  counter(page).update(1)
  if has("abstract"){
    {
      show heading:it=>center-line([摘　　要],fs:14pt,below:12pt)
      heading([摘要],numbering:none)
    }
    s("abstract")
    if meta.keywords_list.len()>0{
      block(above:12pt,{
        set par(first-line-indent:0pt)
        [#text(font:zh-sans,weight:"bold")[关键词：]#meta.keywords_list.join("；")]
      })
    }
    pagebreak(weak:true)
  }
  if has("abstract-en"){
    {
      show heading:it=>center-line([Abstract],fs:14pt,face:latin-serif,below:12pt)
      heading([ABSTRACT],numbering:none)
    }
    {
      set text(font:latin-serif,lang:"en")
      s("abstract-en")
      if meta.keywords_en_list.len()>0{
        block(above:12pt,{
          set par(first-line-indent:0pt)
          [#strong[Keywords: ]#meta.keywords_en_list.join("; ")]
        })
      }
    }
    pagebreak(weak:true)
  }
  let nodes(c)=if c.has("children"){c.children}else{(c,)}
  if nodes(slots.body).any(x=>x.func()==heading){
    center-line([目　　录],fs:14pt,below:12pt)
    {
      set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
      outline(title:none,depth:2,indent:1em)
    }
    pagebreak(weak:true)
  }
  counter(page).update(1)
  counter(heading).update(0)
  set page(..paper,header:header,numbering:"1",number-align:center+bottom)
  show heading.where(level:1):it=>{
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    it
  }
  let by-chapter(n)=numbering("1.1",calc.max(1,counter(heading).get().first()),n)
  set figure(numbering:by-chapter,gap:8pt)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  set table(inset:5pt,align:left+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:n=>[(#by-chapter(n))],supplement:[式])
  show footnote.entry:set text(size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  slots.body
  if has("bibliography") or has("bib_manual"){
    pagebreak(weak:true)
    heading([参考文献],numbering:none)
    if slots.bib_entries.len()>0{
      if has("bib_manual"){s("bib_manual")}
      oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:6pt,entry-spacing:6pt)
    }else if has("bibliography"){
      render-bib(s("bibliography"),size:12pt,leading:6pt,entry-spacing:6pt)
    }else if has("bib_manual"){s("bib_manual")}
  }
  if has("acknowledgements") and not meta.is_blind{
    pagebreak(weak:true)
    heading([致谢],numbering:none)
    s("acknowledgements")
  }
  if has("appendix"){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{[附录 #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())})
    set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(1,counter(heading).get().first()),n))])
    if not nodes(s("appendix")).any(x=>x.func()==heading and x.depth==1){heading([])}
    s("appendix")
  }
}
