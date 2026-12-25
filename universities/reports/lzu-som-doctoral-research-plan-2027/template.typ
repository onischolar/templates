#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
  }

  show:oni-academic-defaults
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none{d}else{x}}
  let s(k,d:[])={let x=slots.at(k,default:d);if x==none{d}else{x}}
  let has(x)=x!=[] and x!=[ ] and x!="" and x!=none
  let blind=m("is_blind",d:false)
  let names=if blind{()}else{m("authors",d:()).map(x=>x.at("name",default:"")).filter(has)}
  let title=m("title")
  let cn=zh-serif
  let gray=rgb("#e6e6e6")
  let fmt(x,z:12pt,w:"regular",lead:8pt)={
    set text(font:cn,size:z,top-edge:z,bottom-edge:0pt,weight:w,lang:"zh")
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    x
  }
  let label(t,y:10.3pt)=block(inset:(top:y,bottom:8.9pt),fmt(t))
  let field(t,y:10.3pt,empty:61.8pt)=block(inset:(top:y,bottom:8.9pt),{
    if has(t){underline(offset:2pt,stroke:.6pt,fmt(t,lead:6pt))}
    else{box(height:12pt,place(bottom+left,dy:2pt,line(length:empty,stroke:.6pt)))}
  })
  let area(x)=block(width:100%,fill:gray,breakable:false,x)
  set document(title:title,author:names)
  set page(paper:"a4",margin:(x:90pt,y:72pt),header:none,footer:none)
  set text(font:cn,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh",fill:black)
  set par(first-line-indent:(amount:24pt,all:true),leading:8pt,spacing:8pt,justify:true)
  v(15.4pt)
  block(width:100%,above:0pt,below:0pt,align(center,fmt([兰州大学管理学院#m("cohort",d:"2027")年报考攻读博士学位研究生],z:18pt)))
  v(59.1pt)
  block(width:100%,above:0pt,below:0pt,align(center,fmt([科研计划书],z:20pt,w:"bold")))
  v(43.4pt)
  area({
    if not blind {
      context {
        let name-text=names.join("、")
        if measure(box(fmt(name-text))).width > 82pt {
          grid(columns:(60pt,1fr),align:left+top,label([姓　　名：]),field(name-text),label([所学专业：]),field(m("degree-major")))
        }else{
          grid(columns:(60pt,82pt,84pt,1fr),align:left+top,label([姓　　名：]),field(name-text),label([所学专业：]),field(m("degree-major")))
        }
        grid(columns:(60pt,82pt,84pt,1fr),align:left+top,
          label([报考学科：],y:32.4pt),field(m("discipline"),y:32.4pt),
          label([报考研究方向：],y:32.4pt),field(m("direction"),y:32.4pt))
      }
    }
    grid(columns:(60pt,1fr),align:(left+top,left+top),
      label([研究题目：],y:32.4pt),field(title,y:32.4pt))
  })
  v(33pt)
  {
    set text(style:"italic")
    [说明：请按以下结构，用不超过 #emph[5000] 字说明攻读博士学位期间拟开展的研究。#text(fill:rgb("#ff0000"))[科研计划书须由申请人原创并独立完成；抄袭、造假或请人代写将导致取消报考或入学资格。]]
    parbreak()
  }
  set heading(numbering:none)
  show heading: it=>{
    let y=if it.level==1{24pt}else{36pt}
    block(width:100%,sticky:true,above:if it.level==1{20pt}else{8pt},below:8pt,inset:(left:y),fmt(it.body,w:"bold"))
  }
  show footnote.entry:set text(font:cn,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:set text(font:cn,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:image): q=>context{
    if q.placement==none {block(above:20pt,below:20pt,q)}
    else {set place(clearance:calc.max(20pt,place.clearance.to-absolute()));q}
  }
  show figure.where(kind:table):set block(above:20pt,below:20pt,breakable:true)
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show table.cell:set text(font:cn,size:10.5pt)
  let sections=("研究背景和意义","研究问题","研究目标","研究主要内容","研究思路和方法","预期结果和创新点")
  let raw=s("body")
  let top(x)=x.func()==heading and x.fields().at("level",default:x.fields().at("depth",default:1)) in (1,auto)
  let xs=if raw.has("children"){raw.children}else{(raw,)}
  let blocks=()
  let intro=[]
  let part=[]
  let current=[]
  let keep(x)=if x.has("children"){x.children.any(keep)}else if x.func() in (parbreak,metadata,heading,(context []).func()) or x==[] or x==[ ]{false}else if x.has("text"){x.text.match(regex("\\S"))!=none}else{true}
  for x in xs {
    if top(x){
      if has(current){blocks.push((current,part))}
      else {intro=part}
      current=x;part=[]
    }else{part+=x}
  }
  if has(current){blocks.push((current,part))}
  else {intro=part}
  let bib=s("bibliography")
  for (i,label) in sections.enumerate(){
    if i>=blocks.len() and not (i==0 and keep(intro)) {
      block(width:100%,above:20pt,below:8pt,inset:(left:24pt),fmt([#numbering("一、",i+1)#label],w:"bold"))
    }else{
      let source=if i < blocks.len(){blocks.at(i).first()}else{none}
      let norm-source=if source==none{""}else{source.body.fields().at("text",default:"").replace(regex("^[一二三四五六1-6]+[、.．]\\s*"),"")}
      preserve-heading(if norm-source==label{source}else{none},heading(level:1,numbering:none,[#numbering("一、",i+1)#label]))
      if i==0 and keep(intro){intro}
      if i < blocks.len() {
        let p=blocks.at(i)
        let body=p.first().body
        let norm=body.fields().at("text",default:"").replace(regex("^[一二三四五六1-6]+[、.．]\\s*"),"")
        if norm!=label{preserve-heading(p.first(),heading(level:2,numbering:none,body))}
        if keep(p.last()){p.last()}
      }
    }
  }
  for block in blocks.slice(calc.min(6,blocks.len())){
    preserve-heading(block.first(),heading(level:2,numbering:none,block.first().body))
    block.last()
  }
  if has(bib) {
    heading(level:1,numbering:none,[参考文献])
    render-bib(bib,size:12pt,leading:8pt,entry-spacing:8pt)
  }else{
    block(width:100%,above:20pt,below:8pt,inset:(left:24pt),fmt([参考文献],w:"bold"))
  }
  let rule(w)=box(width:w,height:1pt,line(length:w,stroke:.6pt))
  if not blind {
    block(width:100%,above:33pt,fill:gray,breakable:false,inset:(top:41.5pt,bottom:28.5pt),fmt([考生签名：#rule(61.8pt)　日期：#rule(26.8pt)年 #rule(10.7pt)月 #rule(10.7pt)日]))
  }
}
