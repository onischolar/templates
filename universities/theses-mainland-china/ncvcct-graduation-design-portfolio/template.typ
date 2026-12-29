#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let names=if meta.is_blind {()} else {meta.authors.map(a=>a.name)}
  let song=(..zh-serif,..latin-serif)
  let hei=(..zh-sans,..latin-sans)
  let fang=(..zh-fangsong,..latin-serif)
  let frame=(paper:"a4",margin:(top:37mm,bottom:35mm,left:28mm,right:26mm))
  let lead=8pt
  let title(body,size:16pt,font:hei)=align(center,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    text(body,font:font,size:size,weight:"bold")
  })
  set document(title:meta.title,author:names)
  set text(font:song,size:14pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  if not meta.is_blind {
    set page(..frame,header:none,numbering:none,footer-descent:10mm,
      footer:context {
        let end=query(<nc-design-end>).first()
        align(center,text([1 / #end.location().page()],font:latin-serif,size:9pt))
      })
    align(center,image("wordmark.png",width:132mm, alt: "南充文化旅游职业学院校徽及中英文校名"))
    v(12mm)
    title([#m("cohort") 年学生毕业设计成果],size:22pt)
    v(12mm)
    align(center,block(width:111mm,{
      set par(first-line-indent:0pt,leading:8pt,spacing:7pt,justify:false)
      let row(k,v,u:false)=grid(columns:(35mm,1fr),column-gutter:2mm,k,
        if u {block(width:100%,stroke:(bottom:.45pt),inset:(bottom:3pt),v)}else {v})
      row([毕业设计题目：],meta.title)
      row([学生姓名：],names.map(n=>box(n)).join([、]))
      row([学生学号：],m("studentid"))
      row([班　　级：],m("class_info"))
      row([专　　业：],m("major"))
      row([所在系部：],m("department"))
      row([指导教师：],m("advisor"),u:true)
      row([时　　间：],m("date"),u:true)
    }))
    v(9mm);title([南充文化旅游职业学院教务处制],size:16pt,font:fang)
    pagebreak()
  }
  let footer(n)=context align(center,text(counter(page).display(n),font:latin-serif,size:10.5pt))
  set page(..frame,header:none,numbering:"I",footer:footer("I"),footer-descent:10mm)
  counter(page).update(1)
  set heading(numbering:(..a)=>{
    let v=a.pos();let n=v.last()
    if v.len()==1 {[#numbering("一",n)、]} else if v.len()==2 {[（#numbering("一",n)）]}
    else if v.len()==3 {[#[#n].]} else if v.len()==4 {[（#n）]} else {numbering("1.1",..v)}
  })
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading: set block(above:lead,below:lead)
  show heading: set text(font:hei,size:14pt,weight:"bold")
  show heading.where(numbering:none): set align(center)
  title([目　录]);v(11pt)
  {set par(first-line-indent:0pt,leading:lead,spacing:lead);outline(title:none,depth:4,indent:1em)}
  set page(..frame,header:none,numbering:"1",footer:footer("1"),footer-descent:10mm)
  counter(page).update(1)
  if not meta.is_blind and m("declaration")!="" {
    oni-embed-pdf-pages(m("declaration"));pagebreak(weak:true)
  }
  title(meta.title);v(9pt)
  let top(s)=heading(numbering:none,outlined:true,level:1,s)
  if "introduction" in slots {let intro-content=slots.introduction
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(c=>c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1)))
    if intro-titled {
      for item in intro-nodes{
        if item.func()==heading and item.depth==1{{set heading(numbering:none);item}}else{item}
      }
    }else{top[引言]; intro-content}}
  show figure.caption: set align(center)
  show figure.caption: set text(font:song,size:10.5pt)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show table.cell: set text(font:song,size:10.5pt)
  set math.equation(numbering:"(1)",number-align:right+horizon)
  slots.body
  if slots.bibliography not in (none,[]) {pagebreak(weak:true);top[参考文献];render-bib(slots.bibliography)}
  if not meta.is_blind and "acknowledgements" in slots {pagebreak(weak:true);top[致谢];slots.acknowledgements}
  if "appendix" in slots {pagebreak(weak:true);top[附录];{show heading: set heading(numbering:none);slots.appendix}}
  [#metadata(none)<nc-design-end>]
}
