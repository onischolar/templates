#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
  }

  show:oni-academic-defaults
  let m(k,d:"")={let x=meta.at(k,default:d);if x==none {d}else{x}}
  let s(k,d:[])={let x=slots.at(k,default:d);if x==none {d}else{x}}
  let has(x)=x!=[] and x!="" and x!=[ ]
  let title=m("title")
  let title-en=m("title_en")
  let blind=m("is_blind",d:false)
  let aa=if blind {()}else{m("authors",d:())}
  let names=aa.map(x=>x.at("name",default:"")).filter(x=>x!="")
  let cn=(..latin-serif.slice(0,2),..zh-serif).dedup()
  let hei=(..zh-sans,..latin-serif).dedup()
  let face(c,f:cn,z:12pt,w:"regular",fill:black)=text(font:f,size:z,top-edge:z,bottom-edge:0pt,weight:w,fill:fill,c)
  let flat(c,ld:6pt)={set par(first-line-indent:0pt,justify:false,leading:ld,spacing:ld);c}
  let bold-title(c)=block(width:100%,sticky:true,above:0pt,below:9pt,align(center,flat(face(c,f:hei,z:16pt))))
  let mark(k)=[#metadata(k)<sysu-section-head>]
  let appendix-tag=state("sysu-appendix-tag","")
  let footer=context{
    let p=here().page()
    let f=query(<sysu-abstract-first>).first(default:none)
    let b=query(<sysu-body-first>).first(default:none)
    if b!=none and p>=b.location().page(){align(center,flat(face(str(p - b.location().page() + 1),z:10.5pt)))}
    else if f!=none and p>=f.location().page(){align(center,flat(face(numbering("I",p - f.location().page() + 1),z:10.5pt)))}
  }
  let header=context{
    let p=here().page()
    let item=query(<sysu-section-head>).filter(a=>a.location().page()<=p).last(default:none)
    if item!=none and has(item.value){
      let name=item.value
      align(center,flat(face(name,z:10.5pt)))
      v(2pt)
      line(length:100%,stroke:.7pt)
    }
  }
  set document(title:title,author:names)
  set page(paper:"a4",margin:(left:30mm,right:30mm,top:25mm,bottom:20mm),header:header,header-ascent:31%,footer:footer,footer-descent:31%)
  set text(font:cn,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh",fill:black,overhang:false)
  set par(first-line-indent:(amount:24pt,all:true),leading:6pt,spacing:6pt,justify:true)
  let sv(k)=if blind {""}else{m(k)}
  let advisor=(sv("advisor"),sv("advisor-rank")).filter(has).join(" ")
  let dept=if m("department")=="" {"电子与信息工程学院"}else{m("department")}
  let fields=(( [姓　 名],names.join("、")),([学　 号],sv("student-id")),([院　 系],dept),([专　 业],m("major")),([指导教师],advisor))
  let lines(data,start:64pt,labelw:72pt,valuew:230pt,z:15pt)={
    block(width:100%,{
      set text(size:z,top-edge:z,bottom-edge:0pt,font:hei)
      set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
      pad(left:start,grid(columns:(labelw,valuew),row-gutter:18pt,align:(left+top,left+top),
        ..data.map(x=>(x.at(0),block(width:100%,inset:(bottom:3pt),stroke:(bottom:.45pt),if has(x.at(1)){x.at(1)}else{v(z)}))).flatten()
      ))
    })
  }
  let green=rgb("#00653b")
  block(width:100%,height:103pt,place(left+top,dx:12.9pt,image("seal.jpg",width:123.1pt,height:100.75pt,alt:"中山大学校徽")))
  v(16pt)
  align(center,flat(face([本科生毕业论文（设计）],f:hei,z:36pt,w:"bold",fill:green)))
  v(9pt)
  place(left,dx:-30mm,line(length:210mm,stroke:2pt+green))
  v(10pt)
  place(left,dx:-30mm,line(length:210mm,stroke:.7pt+green))
  v(66pt)
  block(width:100%,breakable:false,below:38pt,
    pad(left:35pt,grid(columns:(61pt,1fr),align:(left+top,left+top),
      flat(face([题目：],f:hei,z:22pt)),
      block(width:90%,stroke:(bottom:.6pt),inset:(bottom:5pt),flat(face(title,f:hei,z:22pt),ld:10pt)))))
  lines(fields)
  if m("date")!="" {v(20pt);align(center,flat(face(m("date"),f:hei)))}
  pagebreak()
  v(126pt)
  block(width:100%,breakable:false,below:57pt,align(center,flat(face(title,f:hei,z:22pt),ld:10pt)))
  block(width:100%,breakable:false,below:47pt,align(center,flat(face(title-en,f:latin-serif,z:22pt),ld:10pt)))
  lines(fields,start:59pt,labelw:75pt,z:16pt)
  if m("date")!="" {v(20pt);align(center,flat(face(m("date"),f:hei,z:14pt)))}
  if not blind {
    pagebreak()
    v(36pt)
    bold-title([学术诚信声明])
    {
      set par(first-line-indent:(amount:24pt,all:true),leading:21.05pt,spacing:21.05pt,justify:true)
      [本人郑重声明：所呈交的毕业论文（设计），是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文（设计）不包含任何其他个人或集体已经发表或撰写过的作品成果。对本论文（设计）的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本论文（设计）的知识产权归属于培养单位。本人完全意识到本声明的法律结果由本人承担。]
    }
    v(36pt)
    block(width:100%,inset:(left:192pt),flat([作者签名： #box(width:96pt,line(length:100%,stroke:.4pt))]))
    v(42pt)
    block(width:100%,inset:(left:192pt),flat([日　　期： #box(width:96pt,line(length:100%,stroke:.4pt))]))
  }
  let kw=m("keywords_list",d:())
  let ke=m("keywords_en_list",d:())
  let cn-abstract=s("abstract") not in (none,[],[ ]) or kw.len()>0
  let en-abstract=s("abstract-en") not in (none,[],[ ]) or ke.len()>0
  pagebreak()
  [#metadata(none)<sysu-abstract-first>]
  if cn-abstract {
    mark([摘要])
    bold-title([摘　要])
    s("abstract")
    if kw.len()>0 {flat([*关键词：*#kw.join("，")])}
    pagebreak()
  }
  if en-abstract {
    mark([ABSTRACT])
    {
      set text(font:latin-serif,lang:"en",region:"US")
      block(width:100%,sticky:true,below:9pt,align(center,flat(face([ABSTRACT],f:latin-serif,z:16pt,w:"bold"))))
      s("abstract-en")
      if ke.len()>0 {flat([*Keywords:* #ke.join(", ")])}
    }
    pagebreak()
  }
  mark([目录])
  bold-title([目　录])
  show outline.entry: it=>link(it.element.location(),it.indented(it.prefix(),[#it.body() #box(width:1fr,it.fill) #context {
    let b=query(<sysu-body-first>).first(default:none)
    if b!=none {str(it.element.location().page() - b.location().page() + 1)}
  }]))
  flat(outline(title:none,depth:4))
  pagebreak()
  [#metadata(none)<sysu-body-first>]
  mark([])
  counter(heading).update(0)
  set heading(numbering:"1.1")
  show heading: it=>{
    let l=it.level
    if l==1 {
      pagebreak(weak:true)
      mark(it.body)
    }
    let n=if it.numbering!=none {context [#counter(heading).display(it.numbering) #h(.6em)]}else{[]}
    let content=n+it.body
    let b=if l==1 {align(center,flat(face(content,f:hei,z:16pt)))}
        else if l==2 {flat(face(content,f:hei,z:14pt))}
        else {pad(left:24pt,flat(face(content,w:"bold")))}
    block(width:100%,above:9pt,below:9pt,sticky:true,b)
  }
  set math.equation(numbering:"(1)",number-align:right)
  set footnote(numbering:n=>if n<=20 {("①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳".clusters()).at(n - 1)}else{str(n)})
  show footnote.entry:set text(font:cn,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],gap:7pt,numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:set text(font:cn,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show figure.where(kind:image): it=>context{
    if it.placement==none {block(above:18pt,below:18pt,it)}
    else{set place(clearance:calc.max(18pt,place.clearance.to-absolute()));it}
  }
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show table.cell: it=>{
    set align(left+top)
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
    it.body
  }
  show figure.where(kind:table): q=>{
    let raw=if q.body.func()==table {q.body}else if q.body.has("children"){q.body.children.find(v=>v.func()==table)}else{none}
    if raw==none {q}else{
      let tracks=raw.at("columns",default:())
      let form=repr(tracks)
      let cols=if form.starts-with("(") {calc.max(1,tracks.len())}else if form.match(regex("^[0-9]+$"))!=none {calc.max(1,int(tracks))}else{1}
      let head=raw.children.first(default:none)
      let header-items=if head!=none and head.func()==table.header {head.children}else{()}
      let area=header-items.filter(x=>x.func()!=table.hline and x.func()!=table.vline).fold(0,(total,x)=>total + if x.func()==table.cell {x.at("colspan",default:1)*x.at("rowspan",default:1)}else{1})
      let last=calc.max(0,calc.ceil(area/cols) - 1)
      let qloc=q.location()
      set table(stroke: (_,y)=>(top:if y==0{.9pt},bottom:if header-items.len()>0 and y==last{.5pt}))
      show table.cell: it=>context {
        set align(left+top)
        set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
        if header-items.len()>0 and it.y==0 and here().page()>qloc.page() and it.x+it.colspan==cols {
          let num=counter(figure.where(kind:table)).at(qloc).first()
          let prefix=appendix-tag.at(qloc)
          place(right+top,dy:-17pt,box(width:75pt,align(right,flat(face([续表#prefix#num],z:10.5pt)))))
        }
        it.body
        if header-items.len()>0 and it.y + it.rowspan - 1 == last {v(3pt)}
      }
      if raw.children.len()<=1+cols*3{q}else{
        block(width:100%,breakable:true,{
          if q.caption!=none{block(sticky:true,above:0pt,below:q.gap,q.caption)}
          show block:set block(breakable:true)
          q.body
        })
      }
    }
  }
  if has(s("body")){s("body")}
  let entries=s("bib_entries",d:())
  if entries.len()>0 or (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    heading(level:1,numbering:none,[参考文献])
    {
      set text(font:cn,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
      {set par(first-line-indent:0pt,hanging-indent:2em,leading:5.25pt,spacing:5.25pt); slots.at("bib_manual", default: none)}
      if entries.len()>0 {oni-bib-default(mode:"hanging",entries:entries,leading:5.25pt,entry-spacing:5.25pt)}
    }
  }
  if not blind and has(s("achievements")) {heading(level:1,numbering:none,[科研成果目录]);s("achievements")}
  if has(s("appendix")) {
    let raw=s("appendix")
    let nodes=if raw.func()==[].func(){raw.children}else{(raw,)}
    let first=nodes.position(x=>x.func()==heading and x.at("depth",default:1)==1)
    if first!=none and first>0 {let pre=nodes.slice(0,first);let anchor=if pre.len()>0 and repr(pre.last().func())=="context"{(pre.pop(),)}else{()};nodes=anchor+(nodes.at(first),)+pre+nodes.slice(first+1)}
    let chunks=()
    let group-title=none
    let items=[]
    for x in nodes{
      if x.func()==heading and x.depth==1 {
        if items!=[] or group-title!=none{chunks.push((group-title,items))}
        group-title=x
        items=[]
      }else{items+=x}
    }
    if items!=[] or group-title!=none{chunks.push((group-title,items))}
    let meaningful(c)=if c.has("children") {c.children.any(meaningful)} else if c.func() in (parbreak,metadata,heading,(context []).func()) or c==[ ] or c==[] {false} else if c.has("text") {c.text.match(regex("\\S"))!=none}else{true}
    chunks=chunks.filter(pair=>meaningful(pair.last()))
    for (i,pair) in chunks.enumerate() {
      let letter=numbering("A",i+1)
      let label=if pair.first()==none {[附录 #letter]}else{[附录 #letter #pair.first().body]}
      preserve-heading(pair.first(),heading(level:1,numbering:none,label))
      appendix-tag.update(letter)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      counter(heading).update(0)
      {
        set heading(numbering:(..ns)=>{let indexes=ns.pos();let lv=if indexes.len()>1 {indexes.slice(1)}else{indexes};[附 #letter#numbering("1.1",..lv)]})
        show figure.where(kind:image):set figure(numbering:n=>[#letter#n])
        show figure.where(kind:table):set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        pair.last()
      }
    }
    appendix-tag.update("")
  }
  if not blind and has(s("acknowledgements")) {heading(level:1,numbering:none,[致谢]);s("acknowledgements")}
}
