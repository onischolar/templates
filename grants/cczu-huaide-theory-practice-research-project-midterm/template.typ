#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show std.heading: set text(size:14pt)
  let b=meta.is_blind
  let a=if b {()} else {meta.authors}
  let lead=a.at(0,default:(:))
  let who(x)=x.at("name",default:"")
  let g(k)={let v=meta.at(k,default:"");if v==none {""}else{v}}
  let p(k)=if b {""}else{g(k)}
  let w(s,width)=context {
    for m in (if s==none {""}else{str(s)}).matches(regex("[!-~]+|[^!-~]+")) {
      let x=m.text
      if x.match(regex("^[!-~]+$"))==none or measure(text(x)).width<=width {text(x)}
      else {let l="";for c in x.clusters(){if l!="" and measure(text(l+c)).width>width {text(l);linebreak();l=c}else{l+=c}};text(l)}
    }
  }
  let hc(v,x)=grid(columns:(0pt,1fr),align:horizon,box(height:v),x)
  let td(n,x)=table.cell(colspan:n,x)
  let s(k)=slots.at(k,default:[])
  let sel(v,k)=if g(k)==v {"√"}else{"　"}
  let members=a.slice(calc.min(a.len(),1)).map(who).join("、")
  set document(title:meta.title,author:a.map(who))
  set text(font:zh-serif,lang:"zh",size:14pt,top-edge:1em,bottom-edge:0pt,overhang:false)
  set par(leading:10pt,spacing:10pt)
  set page(paper:"a4",margin:(left:76pt,right:76pt,top:77.5pt,bottom:63pt))
  align(center,text(size:16pt,weight:"bold")[常州大学怀德学院])
  v(14.5pt)
  align(center,text(size:16pt,weight:"bold")[思想政治理论与实践研究会课题中期检查表])
  v(10pt)
  block(above:0pt,below:0pt,table(columns:(96pt,92pt,71pt,184pt),stroke:.6pt,inset:4pt,align:center+horizon,
    hc(30pt,[课题名称]),td(3,w(meta.title,333pt)),
    hc(31pt,[项目主持人]),w(who(lead),81pt),[参与人员],w(members,173pt)))
  block(above:0pt,below:0pt,{
    set par(leading:18pt,spacing:18pt)
    table(columns:(96pt,92pt,71pt,59pt,70pt,55pt),stroke:.6pt,inset:4pt,align:center+horizon,
      hc(117pt,[项目资助类型]),text(size:12pt)[重 点 资 助#linebreak()（#sel("重点资助","grant_type")）#linebreak()一 般 资 助#linebreak()（#sel("一般资助","grant_type")）],
      [经　 费#linebreak()（元）],w(p("funding"),50pt),[立项时间],w(g("start_date"),46pt))
  })
  block(above:0pt,below:0pt,table(columns:(96pt,163pt,184pt),stroke:.6pt,inset:4pt,align:left+horizon,
    hc(23pt,[课题性质]),[理论研究　（#sel("理论研究","nature")）],[实践操作　（#sel("实践操作","nature")）]))
  let field(label,k,min,bib:false)=block(width:100%,stroke:.6pt,inset:5pt,breakable:true,above:0pt,below:0pt,context {
    block(sticky:true,above:0pt,below:8pt,label)
    let c={if k!="spending" or not b {s(k)};if bib and (slots.at("bibliography",default:none) not in (none,[],[ ])) {render-bib(slots.bibliography)}}
    let z=measure(block(width:433pt,c)).height
    c
    if z < min {v(min - z)}
  })
  field([目前项目进展情况（包括调研情况、资料收集等）],"body",94pt,bib:true)
  field([经费使用情况],"spending",85pt)
  field([后续研究计划],"next_steps",77pt)
  block(width:100%,stroke:.6pt,inset:(x:5pt,y:4pt),above:0pt,below:0pt,breakable:false,sticky:true,{
    pad(left:232pt,grid(columns:(74pt,1fr),align:left,[填 表 人：],block(width:98pt,inset:(bottom:1pt),stroke:(bottom:.5pt),w(p("filler"),94pt)),[填表日期：],block(width:98pt,inset:(bottom:1pt),stroke:(bottom:.5pt),w(p("date"),94pt))))
  })
  v(5pt);text(size:10.5pt)[（注：表格如填写不下，可另附材料说明）]
}
