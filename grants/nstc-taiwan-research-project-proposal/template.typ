#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let body-real=seq(slots.body).any(x=>x!=none and (x.func() in (heading,figure,math.equation,list,enum) or (x.func()==text and x.text.match(regex("\\S"))!=none)))
  let english=meta.lang.starts-with("en")
  let words(en,zh)=if english{en}else{zh}
  let family=if english{latin-serif}else{zh-kai}
  let lead=if g("line_spacing")=="25pt"{13pt}else{2pt}
  let start=if str(g("folio_start")).match(regex("^[1-9][0-9]*$"))!=none{int(g("folio_start"))}else{1}
  let total=if str(g("folio_total")).match(regex("^[1-9][0-9]*$"))!=none{int(g("folio_total"))}else{none}
  set document(title:meta.title)
  let footer=context{
    set text(font:family,size:12pt)
    set par(first-line-indent:0pt,justify:false)
    let n=counter(page).get().first() + start - 1
    let count=counter(page).final().first() + start - 1
    let full=if total==none{count}else{calc.max(count,total)}
    grid(columns:(1fr,1fr),align:(left,right),
      words([Form CM03],[表 CM03]),
      words([page #n of #full pages],[共 #full 頁　第 #n 頁]))
  }
  set page(paper:"a4",margin:20mm,header:none,footer:footer,footer-descent:0pt,numbering:none)
  show:oni-academic-defaults
  show:oni-figures.with(layout:p=>{
    p.words
    if p.above{
      block(sticky:true,above:6pt,below:7pt,p.captions)
      p.body
    }else{
      p.body
      block(above:7pt,below:6pt,p.captions)
    }
    if p.note!=none{block(above:3pt,align(left,p.note))}
    p.footnotes
  })
  set text(font:family,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:if english{1em}else{2em},all:true),leading:lead,spacing:lead,justify:true)
  set heading(numbering:if english{"1.1"}else{(..ns)=>{
    let n=ns.pos()
    if n.len()==1{numbering("(一)",n.first())}
    else{numbering("1.1",..n)}
  }})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:0pt,justify:false)
  show heading:set block(sticky:true,above:calc.max(6pt,lead),below:calc.max(5pt,lead))
  show table:set text(size:12pt)
  show table:set par(first-line-indent:0pt,leading:lead,spacing:0pt)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:0pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  block(sticky:true,below:9pt,text(words([III. Contents of Grant Proposal (written in Chinese or English):],[三、研究計畫內容（以中文或英文撰寫）：]),size:14pt,weight:"bold"))
  if not body-real and not (has("background") or has("methods") or has("results") or has("integration")) and meta.title!=""{meta.title;parbreak()}
  if body-real{slots.body}
  let part(k,title)=if has(k){
    heading(title)
    s(k)
    parbreak()
  }
  part("background",words([Research project’s background],[研究計畫之背景]))
  part("methods",words([Methods, procedures, and implementation schedule],[研究方法、進行步驟及執行進度]))
  part("results",words([Anticipated results and achievements],[預期完成之工作項目及成果]))
  part("integration",words([Integrated research project],[整合型研究計畫說明]))
  if has("bibliography"){
    heading(words([References],[參考文獻]),numbering:none)
    render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:lead)
  }
}
