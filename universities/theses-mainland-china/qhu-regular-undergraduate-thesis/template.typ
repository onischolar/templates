#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
  }

  let blind=meta.is_blind
  let g(k,d:"")=meta.at(k,default:d)
  let p(k)=if blind{""}else{g(k)}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let face=(..latin-serif,..zh-serif)
  let sheet=(paper:"a4",margin:(left:30mm,right:25mm,top:25mm,bottom:25mm))
  let new()=pagebreak(weak:true)
  let fixed(c)=page(..sheet,numbering:none,header:none,footer:none,c)
  let cen(c,n:16pt,f:face,w:"bold")=align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:6pt,justify:false)
    text(c,font:f,size:n,weight:w)
  }))
  let field(c)=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),text(c,size:15pt))
  let u(i)=if i<=20{str.from-unicode(9311+i)}else{str(i)}
  let hnum(..x)={
    let a=x.pos();let l=a.len();let n=a.at(-1,default:1)
    if l==0{[]}else if l<=3{numbering("1.1",..a)}else if l==4{[（#n）]}else{u(n)}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  if p("cover_pdf")!=""{oni-embed-pdf-pages(p("cover_pdf"),pages:(1,))}
  else{fixed({
    set par(first-line-indent:0pt,leading:6pt,justify:false)
    align(center,image("school-name.jpg",width:74.3mm));v(12mm)
    cen(if g("design")==true{[本科生毕业设计]}else{[本科生毕业论文]},n:26pt)
    v(if str(meta.title).clusters().len()>36{16mm}else{26mm})
    cen(meta.title);if g("title_en")!=""{v(4mm);cen(g("title_en"),f:latin-serif)}
    v(1fr)
    align(center,block(width:132mm,grid(columns:(25mm,1fr,12mm,35mm),row-gutter:12pt,align:left+horizon,
      text([院　　系],size:15pt,weight:"bold"),grid.cell(colspan:3,field(p("college"))),
      text([专　　业],size:15pt,weight:"bold"),field(g("major")),[年级],field(g("cohort")),
      text([学生姓名],size:15pt,weight:"bold"),field(names.join("、")),[学号],field(p("student_id")),
      text([指导老师],size:15pt,weight:"bold"),grid.cell(colspan:3,field(p("advisor"))),
      text([完成日期],size:15pt,weight:"bold"),grid.cell(colspan:3,field(p("completion_date"))),
    )))
    v(14mm)
  })}
  if not blind {
    if p("statement_pdf")!=""{oni-embed-pdf-pages(p("statement_pdf"),pages:(1,))}
    else{fixed({
      cen([诚信责任书],n:16pt,w:"regular");v(15mm)
      set text(size:14pt)
      set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
      [本人郑重声明：本人所呈交的毕业论文（设计），是在导师的指导下独立进行研究所取得的成果。毕业论文（设计）中凡引用他人已经发表或未发表的成果、数据、观点等，均已明确注明出处。除文中已经注明引用的内容外，不包含任何其他个人或集体已经发表或在网上发表的论文。]
      parbreak();[特此声明。]
      v(30mm);[论文作者签名：#line(length:21mm,stroke:.4pt)#h(1fr)日期：#line(length:42mm,stroke:.4pt)]
    })}
  }
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  set heading(numbering:hnum)
  let section(c)=heading(c,numbering:none)
  show heading:hd=>{
    let l=hd.level;let n=(16pt,14pt,12pt,12pt).at(l - 1,default:12pt)
    let prefix=if hd.numbering==none{[]}else{context [#counter(heading).display(hd.numbering)#h(1em)]}
    set text(size:n,weight:if l<=2{"bold"}else{"regular"})
    set par(first-line-indent:0pt,leading:20pt - n,spacing:20pt - n,justify:false)
    block(sticky:true,width:100%,above:if l==2{10pt}else{20pt - n},below:if l==1{20pt}else if l==2{10pt}else{8pt},
      align(if l==1{center}else{left},[#prefix#hd.body]))
  }
  let seq(c)=if c.func()==[].func(){c.children}else{(c,)}
  let headings=seq(slots.body).any(x=>x.func()==heading and x.depth==1)
  if headings or "abstract" in slots or "abstract-en" in slots{
    fixed({
      cen([目　录]);v(12pt)
      show outline.entry: set text(size:12pt,weight:"regular")
      show outline.entry: set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
      outline(title:none,indent:2em,depth:3)
    })
  }
  set page(..sheet,header:block(width:100%,stroke:(bottom:.45pt),inset:(bottom:3pt),cen(meta.title,n:10.5pt,w:"regular")),
    header-ascent:6mm,numbering:"1",number-align:center+bottom,footer-descent:5mm)
  counter(page).update(1)
  if "abstract" in slots {
    section([摘　要]);slots.abstract
    if meta.keywords_list.len()>0{v(10pt);block({set par(first-line-indent:0pt);[#strong([关键词：])#meta.keywords_list.join("；")]})}
    new()
  }
  if "abstract-en" in slots {
    set text(font:latin-serif,lang:"en")
    section([ABSTRACT]);slots.at("abstract-en")
    if meta.keywords_en_list.len()>0{v(10pt);block({set par(first-line-indent:0pt);[#strong([Key words: ])#meta.keywords_en_list.join("; ")]})}
    new()
  }
  let tabs=figure.where(kind:table);let figs=figure.where(kind:image)
  show tabs:set figure(supplement:[表],gap:6pt)
  show figs:set figure(supplement:[图],gap:4pt)
  show tabs:set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure.caption:set align(center)
  set table(stroke:none,inset:(x:4pt,y:3pt))
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  let tag(f,kind)=context if f.numbering!=none{let z=counter(kind).at(f.location());if z.len()>0{numbering(f.numbering,..z)}}
  let english(f,c,label,kind)=cen([#label #tag(f,kind)#h(1em)#c],n:10.5pt,f:latin-serif,w:"regular")
  let note(c)=block({set text(size:10.5pt);set par(first-line-indent:0pt,leading:2pt,spacing:2pt);c})
  show figs:f=>{
    show block.where(above:.35em):k=>if k.body.func()==align{note(k.body.body)}else{english(f,k.body,"Fig.",figs)}
    show grid:k=>{
      show block.where(above:.35em):m=>{
        let parts=seq(m.body);let first=parts.at(0,default:none)
        let ch=if first!=none and first.func()==text{first.text}else{""}
        if ch in ("(a)","(b)","(c)","(d)","(e)","(f)","(g)","(h)"){
          block(above:3pt,align(right,text(upper(ch.slice(1,2)),size:10.5pt)))
          if parts.len()>1{note(parts.slice(1).join())}
        }else{block(above:3pt,m.body)}
      }
      k
    }
    f
  }
  let chart(f)={
    let tag=tag(f,tabs)
    show table:t=>{
      let head=t.children.at(0,default:none)
      if head==none or head.func()!=table.header or t.children.any(h=>h.func()==table.hline){t}
      else{
        let n=head.children.len()
        let cont=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page(){block(width:100%,inset:(bottom:5pt),{
          align(right,[续表 #tag])
        })})
        table(columns:t.columns,align:t.align,table.header(cont,table.hline(stroke:1.2pt),..head.children,
          table.hline(stroke:.6pt)),..t.children.slice(1),table.hline(stroke:1.2pt))
      }
    }
    f
  }
  show tabs:f=>{
    if f.caption==none or f.body.func()!= [].func(){chart(f)}
    else{
      let extra=f.body.children.at(-1,default:[])
      show figure.caption.where(position:top):k=>[
        #k
        #{
          show block.where(above:.35em):x=>if x.body.func()!=align{english(f,x.body,"Table",tabs)}
          extra
        }
      ]
      show block.where(above:.35em):x=>if x.body.func()==align{note(x.body.body)}
      chart(f)
    }
  }
  slots.body
  if slots.at("bibliography",default:none) not in (none,[]){
    new();section([参考文献]);render-bib(slots.bibliography,size:12pt,leading:8pt,entry-spacing:8pt)
  }
  if not blind and "acknowledgements" in slots{new();section([致　谢]);slots.acknowledgements}
  let app(c,n)={
    new();section([附录 #n])
    counter(figs).update(0);counter(tabs).update(0);counter(math.equation.where(block:true)).update(0)
    show figs:set figure(numbering:i=>n+str(i))
    show tabs:set figure(numbering:i=>n+str(i))
    show math.equation.where(block:true):set math.equation(numbering:i=>"("+n+str(i)+")")
    c
  }
  if "appendix" in slots {
    let it=seq(slots.appendix);let chunk=();let j=0;let began=false
    for x in it{
      if x.func()==heading and x.depth==1{
        if began and chunk.len()>0{j+=1;app(chunk.join(),numbering("A",j));chunk=()}
        began=true
        chunk.push(preserve-heading(x,heading(x.body,level:2,numbering:none,outlined:false)))
      }else{chunk.push(x)}
    }
    if chunk.len()>0{app(chunk.join(),numbering("A",j+1))}
  }
}
