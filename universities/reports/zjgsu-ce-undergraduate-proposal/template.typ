#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let m(k)=meta.at(k,default:none)
  let s(k) = {
  let content = slots.at(k, default: [])
  if content in (none, [], [ ], "") or k in ("bibliography", "bib_manual") { content }
  else {
   set block(spacing: 8pt)
   set par(spacing: 11.8pt)
   content
  }
 }
  let has(x)=x not in ([],[ ],none,"")
  let blind=m("is_blind")==true
  let nm=if blind or m("authors")==none{()}else{m("authors").map(a=>a.at("name",default:"")).filter(x=>x!="")}
  let pv(k)=if not blind and has(m(k)){m(k)}else{[]}
  let title=m("title")
  let edge=0.65pt+black
  set document(title:title,author:nm)
  set page(paper:"a4",margin:(left:76pt,right:76pt,top:72pt,bottom:72pt),header:none,footer:none)
  set text(font:zh-sans+latin-serif,size:12pt,lang:"zh",top-edge:0.9em,bottom-edge:-0.1em)
  set par(leading:7.8pt,spacing:7.8pt,first-line-indent:0pt,justify:false)
  show raw.where(block:true):oni-raw-block
  show figure:set align(center)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  let fld(label,incoming)=[#strong(label)#incoming]
  let row(v,h,top:false)=block(width:100%,above:0pt,below:0pt,stroke:(left:edge,right:edge,bottom:edge,top:if top{edge}else{none}),inset:(x:6pt),
    grid(columns:(1fr,0pt),align:(left+horizon,horizon),v,box(width:0pt,height:h))
  )
  let blank-line()=v(20.6pt)
  v(16pt)
  align(center,text([浙江工商大学继续教育学院],size:18pt,weight:"bold"))
  v(41pt)
  align(center,[毕业论文开题报告])
  v(14.7pt)
  set block(spacing:0pt)
  row(grid(columns:(103pt,76pt,1fr),
    fld([学生姓名：],nm.join("、")),fld([专业：],pv("major")),fld([指导教师：],pv("adviser"))
  ),34.5pt,top:true)
  row(fld([论文题目：],title),34.5pt)
  block(width:100%,above:0pt,below:0pt,stroke:(left:edge,right:edge,bottom:edge),inset:(x:6pt,top:25pt,bottom:7pt),[
    #grid(columns:(1fr,0pt),grid.cell(breakable:true,[
      #block(sticky:true,text([主要包含以下内容：],font:zh-serif+latin-serif))
      #v(1.4pt)
      #blank-line()
      #if has(s("body")){
        set heading(numbering:"1、")
        set text(font:zh-serif+latin-serif)
        show heading:set text(size:12pt,font:zh-fangsong+latin-serif,weight:"regular")
        s("body")
      } else {
        for item in ([1、选题背景与意义],[2、研究的主要内容与方法],[3、论文的结构]){
          block(text(item,font:zh-fangsong+latin-serif)); blank-line()
        }
      }
      #if has(s("bibliography")) {block(sticky:true,text([4、参考文献],font:zh-fangsong+latin-serif)); render-bib(s("bibliography"), size:12pt)}
      #if not has(s("body")) and not has(s("bibliography")) {block(text([4、参考文献],font:zh-fangsong+latin-serif))}
      #if has(s("appendix")) {s("appendix")}
    ]),box(width:0pt,height:423pt))
    #v(6pt)
    #align(left,pad(left:142.7pt)[（可以插页）])
  ])
  pagebreak(weak:true)
  block(width:100%,above:0pt,below:0pt,stroke:edge,inset:(x:6pt,top:11pt,bottom:8pt),[
    #block(sticky:true,strong([指导教师意见：]))
    #grid(columns:(1fr,0pt),grid.cell(breakable:true,if has(pv("adviser_comment")){pv("adviser_comment")}else{[]}),box(width:0pt,height:103.4pt))
    #align(left,pad(left:216pt,text([指导教师签名：],font:zh-fangsong+latin-serif,weight:"bold",stroke:0.22pt+black)))
    #v(38.2pt)
    #align(left,pad(left:315pt,text([年　月　日],font:zh-fangsong+latin-serif,weight:"bold",stroke:0.22pt+black)))
  ])
}
