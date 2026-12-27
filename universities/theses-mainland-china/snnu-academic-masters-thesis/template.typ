#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  // Preserve the original manuscript heading label on the real semantic heading.
  let labeled(h, target:none) = if target==none {h} else {[#h#target]}

  let g(k) = meta.at(k, default: "")
  let blind = meta.is_blind
  let auth = if blind {()} else {meta.authors.map(a => a.name)}
  let private(k) = if blind {""} else {g(k)}
  let face = latin-serif + zh-serif
  let hei = zh-strong
  let kai = zh-kai
  let geo = (paper: "a4", margin: (x:30mm, top:36mm, bottom:25mm))
  let leaf(c, fill:white) = page(..geo, fill:fill, numbering:none, header:none, footer:none, c)
  let nxt() = pagebreak(weak:true)
  let nodes(c) = if c.func()==[].func() {c.children} else {(c,)}
  let chapter(c) = c.func()==heading and c.at("depth",default:c.at("level",default:1))==1
  let body = nodes(slots.body)
  let txt(c, n:12pt, f:face, w:"regular") = text(c, size:n, font:f, weight:w, top-edge:1em, bottom-edge:0pt)
  let title(c,n:16pt,f:hei,w:"bold") = block(width:100%, sticky:true, {
    set par(leading:calc.max(1pt,20pt - n), spacing:calc.max(1pt,20pt - n), first-line-indent:0pt, justify:false)
    align(center,txt(c,n:n,f:f,w:w))
  })
  let field(s,c) = (txt(s,n:14pt,f:kai),block(width:100%,inset:(bottom:2pt),stroke:(bottom:.55pt),title(c,n:14pt,f:kai,w:"regular")))
  let form(fields) = align(center,block(width:140mm,grid(columns:(34mm,1fr),row-gutter:7pt,column-gutter:3mm,align:left+horizon,..fields.flatten())))
  show: oni-academic-defaults
  set document(title:meta.title,author:auth)
  set text(font:face, size:12pt, lang:meta.lang_code, top-edge:1em, bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  if private("cover_pdf")!="" {oni-embed-pdf-pages(private("cover_pdf"),pages:(1,))}
  else {leaf({
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    grid(columns:(32mm,53mm),row-gutter:5pt,align:left+horizon,
      ..field([分 类 号],g("classification")),..field([密　 级],if g("confidentiality")==""{"公开"}else{g("confidentiality")}),
      ..if blind{()}else{field([学　 号],g("student_id"))})
    v(18mm)
    title([陕西师范大学],n:29pt,f:kai)
    v(9mm);title([硕士学位论文],n:25pt)
    v(16mm);title(meta.title,n:16pt)
    if g("title_en")!="" {v(10pt);title(g("title_en"),n:16pt,f:latin-serif)}
    v(1fr)
    form((..if blind{()}else{(field([作　　者],auth.join("、")),field([指导教师],g("advisor")),..if g("coadvisor")!=""{(field([合作导师],g("coadvisor")),)}else{()})},
      field([一级学科名称],g("major")),field([二级学科名称],g("minor")),field([提交日期],g("date"))))
    v(12mm)
  },fill:rgb("#fbf2cf"))}
  let d = g(if blind {"blind_declaration"} else {"signed_declaration"})
  if d!="" {oni-embed-pdf-pages(d,pages:(1,))}
  else if "unsigned-declaration" in slots {leaf(slots.at("unsigned-declaration"))}
  if not blind and private("defence_committee")!="" {
    context if calc.even(here().page()) {leaf([])}
    oni-embed-pdf-pages(private("defence_committee"),pages:(1,))
  }
  let fol(n) = context align(center,txt(counter(page).display(n),n:9pt))
  set page(..geo,header:none,footer:fol("I"),footer-descent:5mm,numbering:"I")
  counter(page).update(1)
  let a(c,k,en:false) = {
    let fund=if en or private("fund_name")==""{[]}else{
      let f=private("fund_name");let n=private("fund_number")
      footnote([本研究得到#f 基金#if n!=""{[（编号：#n）]}资助。],numbering:"*")
    }
    title(if en{[Abstract]}else{[摘　要#fund]},f:if en{latin-serif}else{hei});v(12pt)
    c
    if k.len()>0 {v(8pt);block({set par(first-line-indent:0pt);[#strong(if en{[Keywords: ]}else{[关键词：]})#k.join(if en{"; "}else{"；"})]})}
    nxt()
  }
  if "abstract" in slots {a(slots.abstract,meta.keywords_list)}
  if "abstract-en" in slots {
    set text(font:latin-serif,lang:"en")
    a(slots.at("abstract-en"),meta.keywords_en_list,en:true)
  }
  let prefix(..n) = {let x=n.pos();if x.len()==1{[第#numbering("一",x.first())章]}else{numbering("1.1",..x)}}
  set heading(numbering:prefix)
  show heading: hd => context {
    let size=(16pt,15pt,14pt,12pt).at(hd.level - 1,default:12pt)
    let gap=(40pt,30pt,20pt,12pt).at(hd.level - 1,default:12pt)
    let n=if hd.numbering==none {[]} else {[#numbering(hd.numbering,..counter(heading).at(hd.location()))#h(1em)]}
    block(width:100%,sticky:true,above:gap,below:gap,{
      set par(first-line-indent:0pt,leading:20pt - size,spacing:20pt - size,justify:false)
      align(if hd.level==1{center}else{left},txt(n+hd.body,n:size,f:hei,w:"bold"))
    })
  }
  show outline.entry: e => link(e.element.location(),block({
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    pad(left:(e.level - 1)*1em,[#e.prefix()#h(.3em)#e.body()#h(.3em)#box(width:1fr,e.fill)#h(.3em)#e.page()])
  }))
  if body.any(chapter) {title([目　录]);v(14pt);outline(title:none,depth:3);nxt()}
  if g("list_figures")==true {title([插图清单]);outline(title:none,target:figure.where(kind:image));nxt()}
  if g("list_tables")==true {title([附表清单]);outline(title:none,target:figure.where(kind:table));nxt()}
  if "symbols" in slots {title([符号说明]);slots.symbols;nxt()}
  let running() = context {
    let main=query(<snnu-main>).first(default:none)
    let n=if main==none{1}else{here().page() - main.location().page() + 1}
    let hd=query(heading.where(level:1)).filter(x=>x.location().page()<=here().page()).last(default:none)
    let c=if calc.even(n) or hd==none {[陕西师范大学硕士学位论文]}
      else if hd.numbering==none {hd.body}
      else {[#numbering(hd.numbering,..counter(heading).at(hd.location()))#h(.55em)#hd.body]}
    set par(first-line-indent:0pt,spacing:0pt)
    title(c,n:10.5pt,f:face,w:"regular")
    v(1.5pt);line(length:100%,stroke:3pt);v(1.5pt);line(length:100%,stroke:.55pt)
  }
  set page(..geo,header:running(),header-ascent:8mm,footer:fol("1"),footer-descent:5mm,numbering:"1")
  counter(page).update(1);counter(footnote).update(0);[#metadata(none)<snnu-main>]
  let figs=figure.where(kind:image)
  let tbls=figure.where(kind:table)
  let mt=math.equation.where(block:true)
  let c=counter("snnu-chapter")
  let fig-num(n) = numbering("1-1",calc.max(1,c.get().first()),n)
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figs:set figure(supplement:[图],numbering:fig-num)
  show tbls:set figure(supplement:[表],numbering:fig-num)
  show tbls:set figure.caption(position:top)
  let caption-en(f,q,key,supp) = context {
    let i=query(q).position(x=>x.location()==f.location())
    let c=g(key).split("\n").at(i,default:"")
    if c!="" and f.caption!=none {
      let n=if f.numbering==none {[]}else{numbering(f.numbering,..counter(q).at(f.location()))}
      title([#supp #n #h(.5em)#c],n:10.5pt,f:latin-serif,w:"regular")
    }
  }
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show tbls: f => {
    show table: t => {
      let head=t.children.at(0,default:none)
      if head!=none and head.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let cells=head.children
        let again=table.cell(colspan:cells.len(),inset:0pt,context if here().page()>f.location().page(){
          block(width:100%,inset:(bottom:5pt),title([表#numbering(f.numbering,..counter(tbls).at(f.location()))（续）],n:10.5pt,f:face,w:"regular"))
        })
        table(columns:t.columns,align:t.align,inset:t.inset,stroke:none,
          table.header(again,table.hline(stroke:1pt),..cells,table.hline(stroke:.6pt)),..t.children.slice(1),table.hline(stroke:1pt))
      }else{t}
    }
    show figure.caption: x => {x;caption-en(f,tbls,"captions_tables_en","Table")}
    f
  }
  show mt:set math.equation(numbering:n=>[(#fig-num(n))],number-align:right)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let started=false
  for x in body {
    if chapter(x) {
      if started {nxt()}
      started=true
      c.step();for q in (figs,tbls,mt){counter(q).update(0)}
    }
    x
  }
  let part(h,c)={nxt();heading(h,numbering:none);c}
  if "conclusion" in slots {let section-content=slots.conclusion
    let section-nodes=if section-content.has("children"){section-content.children}else{(section-content,)}
    let section-titled=section-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if section-titled {
      nxt();
      for it in section-nodes {
        if it.func()==heading and it.depth==1{{set heading(numbering:none);it}}else{it}
      }
    } else { part([结论],slots.conclusion) }}
  if slots.bibliography not in (none,[],[ ]) and "bibliography" in slots {
    part([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:9.5pt,entry-spacing:9.5pt))
  }
  if "appendix" in slots {
    let items=nodes(slots.appendix)
    let k=items.position(chapter)
    if k!=none and k>0{
      let pre=items.slice(0,k)
      let anchor=if pre.len()>0 and repr(pre.last().func())=="context"{(pre.pop(),)}else{()}
      items=anchor+(items.at(k),)+pre+items.slice(k+1)
    }
    if not items.any(chapter){part([附录A],items.join())}
    else {
      let i=0
      for x in items {
        if chapter(x){i+=1;nxt();labeled(heading([附录#numbering("A",i) #h(1em)#x.body],numbering:none),target:x.at("label",default:none));counter(heading).update((i,0))}
        else if x.func()==heading{
          let index=i
          labeled(heading(x.body,level:x.depth,numbering:(..ns)=>numbering("A.1",index,..ns.pos().slice(1))),target:x.at("label",default:none))
        }
        else{x}
      }
    }
  }
  if not blind and "acknowledgements" in slots {part([致谢],slots.acknowledgements)}
  let results=slots.at(if blind{"publications-blind"}else{"publications"},default:none)
  if results!=none {part([攻读硕士学位期间取得的科研成果],results)}
}
