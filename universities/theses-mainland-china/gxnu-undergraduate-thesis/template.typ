#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name).filter(n=>n!="")}
  let title=g("title")
  set document(title:title,author:names)
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6pt,spacing:6pt)
  let centered(c,fs:16pt,font:zh-sans,w:"bold",space:8pt)=block(width:100%,sticky:true,below:space,{
    set text(font:font,size:fs,weight:w)
    set par(first-line-indent:0pt,leading:fs/2,spacing:0pt,justify:false)
    align(center,c)
  })
  centered(title)
  if names.len()>0{centered(names.join("、"),fs:12pt,font:zh-serif,w:"regular")}
  if has("abstract") or has("abstract-en"){
    {
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
      if has("abstract"){
        [#strong[摘要：]#s("abstract")]
        if meta.keywords_list.len()>0{parbreak();[#strong[关键词：]#meta.keywords_list.join("；")]}
      }
      if has("abstract-en"){
        if g("title_en")!=""{centered(g("title_en"),fs:14pt,font:latin-serif)}
        set text(font:latin-serif,lang:"en")
        [#strong[Abstract: ]#s("abstract-en")]
        if meta.keywords_en_list.len()>0{parbreak();[#strong[Keywords: ]#meta.keywords_en_list.join("; ")]}
      }
    }
  }
  let nodes(c)=if c.has("children"){c.children}else{(c,)}
  set heading(numbering:"1.1")
  show heading.where(level:1):set heading(supplement:[章])
  show heading:it=>{
    let fs=(14pt,12pt).at(it.level - 1,default:12pt)
    set text(font:zh-sans,size:fs,weight:"bold")
    set par(first-line-indent:0pt,leading:fs/2,spacing:0pt,justify:false)
    block(width:100%,above:fs,below:6pt,sticky:true,if it.level==1{align(left,it)}else{it})
  }
  if nodes(slots.body).any(x=>x.func()==heading){
    pagebreak(weak:true)
    centered([目　录])
    {
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
      outline(title:none,depth:3,indent:1em)
    }
    pagebreak(weak:true)
  }
  let endnote-label(n)=label("gxnu-endnote-"+str(n))
  set footnote(numbering:"1")
  set footnote.entry(separator:[],gap:0pt,clearance:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context {
    let n=counter(footnote).at(f.location()).first()
    super(link(endnote-label(n),numbering("1",n)))
  }
  set figure(numbering:"1",gap:8pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set table(align:left+top,inset:5pt)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",supplement:[式])
  slots.body
  if has("appendix"){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{[附录 #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())})
    if not nodes(s("appendix")).any(x=>x.func()==heading and x.depth==1){heading([])}
    s("appendix")
  }
  if has("acknowledgements") and not meta.is_blind{
    heading([致谢],numbering:none)
    s("acknowledgements")
  }
  context {
    let notes=query(footnote)
    if notes.len()>0{
      heading([注释],numbering:none)
      for f in notes{
        let n=counter(footnote).at(f.location()).first()
        block(width:100%,{
          set text(size:10.5pt)
          set par(first-line-indent:0pt,hanging-indent:2em,leading:5pt,spacing:5pt)
          [#numbering("1",n)#endnote-label(n) #f.body]
        })
      }
    }
  }
  if has("bibliography") or has("bib_manual"){
    heading([参考文献],numbering:none)
    if slots.bib_entries.len()>0{
      if has("bib_manual"){s("bib_manual")}
      oni-bib-default(mode:"grid",entries:slots.bib_entries,leading:6pt,entry-spacing:6pt)
    }else if has("bibliography"){
      render-bib(s("bibliography"),size:12pt,leading:6pt,entry-spacing:6pt)
    }else if has("bib_manual"){s("bib_manual")}
  }
}
