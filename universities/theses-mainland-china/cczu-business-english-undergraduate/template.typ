#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k,d:"")=meta.at(k,default:d)
  let p(k)=if meta.is_blind{""}else{g(k)}
  let authors=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let face=latin-serif.slice(0,-2)+zh-serif
  let black=latin-serif.slice(0,-2)+zh-sans
  let english=latin-serif
  let sheet=(paper:"a4",margin:(left:25mm,right:25mm,top:28mm,bottom:25mm))
  let leaf(x,margin:sheet.margin)=page(paper:"a4",margin:margin,header:none,footer:none,numbering:none,x)
  let new()=pagebreak(weak:true)
  let cen(x,n:16pt,f:face,w:"bold",lead:4pt)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:lead,justify:false)
    text(x,font:f,size:n,weight:w)
  }))
  let plain(x)=block({set par(first-line-indent:0pt);x})
  show:oni-academic-defaults
  set document(title:meta.title,author:authors)
  show regex("常[ 　]*州[ 　]*大[ 　]*学"):x=>if meta.is_blind{[]}else{x}
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:0pt,justify:true)
  leaf({
    if p("student_id")!=""{align(right,text([学号：#p("student_id")],weight:"bold",size:10.5pt))}
    v(15mm)
    if not meta.is_blind{cen([常 州 大 学],n:34pt,lead:3pt)}else{v(34pt)}
    v(13mm);cen([毕业论文（设计）],n:32pt)
    if g("year")!=""{v(7pt);cen([（#g("year") 届）],n:16pt)}
    v(22mm)
    let val(x)=block(width:100%,inset:(bottom:3pt),stroke:(bottom:.5pt),cen(x,n:14pt,w:"regular"))
    let txt(x)=text(x,size:14pt,weight:"bold")
    let field(k,v)=(txt(k),val(v))
    grid(columns:(35mm,1fr),column-gutter:2pt,row-gutter:12pt,align:left+horizon,
      ..field([题　　目],text(meta.title,font:english,size:14pt)),..field([学　　生],authors.join("、")))
    v(12pt)
    grid(columns:(35mm,1fr,39mm,1fr),column-gutter:2pt,row-gutter:11pt,align:left+horizon,
      ..field([学　　院],if meta.is_blind{[]}else{[外国语学院]}),..field([专业班级],g("major_class")),
      ..field([校内指导教师],p("supervisor")),..field([专业技术职务],p("rank")),
      ..field([校外指导老师],p("external")),..field([专业技术职务],p("rank_ext")))
    v(1fr)
    if p("date")!=""{cen(p("date"),n:14pt)}
    v(10mm)
  },margin:(x:31.75mm,y:25.4mm))
  let num(..x)=x.pos().map(str).join(".")
  let main(l)=query(<cczu-main>).any(q=>q.location().page()<=l.page())
  let folio(l)=if main(l){str(counter(page).at(l).first())}else{numbering("I",counter(page).at(l).first())}
  let foot()=context{
    if not main(here()){cen(folio(here()),n:12pt,f:english,w:"regular")}else{
      let end=query(<cczu-end>).first().location()
      cen([第#folio(here())页 共#folio(end)页],n:12pt,w:"regular")
    }
  }
  let head()=context{
    if main(here()) and not meta.is_blind{cen([常州大学本科生毕业论文（设计）],n:12pt,w:"regular")}
  }
  let pre(k)=if k.numbering==none{[]}else{[#numbering(k.numbering,..counter(heading).at(k.location()))#h(1em)]}
  let title(x,listed:true)=heading(x,numbering:none,outlined:listed)
  set text(font:english,lang:"en")
  set heading(numbering:num)
  show heading:k=>{
    let lv=k.level
    let h=context text([#pre(k)#k.body],font:english,size:if lv==1{16pt}else{(14pt,12pt).at(lv - 2,default:12pt)},weight:if lv<=3{"bold"}else{"regular"})
    block(width:100%,above:9pt,below:9pt,sticky:true,h)
  }
  set page(..sheet,header:head(),header-ascent:5mm,footer:foot(),footer-descent:2mm,numbering:none)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  counter(page).update(1)
  if "abstract" in slots{
    [#metadata([Abstract])<cczu-front>];v(8mm);cen(meta.title,f:english);v(15pt)
    plain([#strong[Abstract]: #slots.abstract])
    if meta.keywords_list.len()>0{v(7pt);plain([#strong[Key Words]: #meta.keywords_list.join("; ")])}
    new()
  }
  if g("abstract_zh")!="" or "abstract-en" in slots{
    [#metadata([摘 要])<cczu-front>];v(8mm);cen(g("title_zh"));v(15pt)
    set text(font:face,lang:"zh")
    if g("abstract_zh")!=""{
      let a=g("abstract_zh").split("

")
      plain([#strong[摘 要]：#a.first()])
      for para in a.slice(1){par(para)}
    }else{plain([#strong[摘 要]：#slots.at("abstract-en")])}
    if g("keywords_zh")!=""{v(7pt);plain([#strong[关键词]：#g("keywords_zh")])}
    new()
  }
  let kids(c)=if c.func()==[].func(){c.children}else{(c,)}
  let full="abstract" in slots or "abstract-en" in slots or kids(slots.body).any(x=>x.func()==heading)
  if full{
    v(4mm);v(18pt)
    context{
      let row=(k,lab,level)=>block(above:6pt,link(k,pad(left:level*18pt,
        text([#lab #box(width:1fr,repeat[.]) #folio(k)],font:face,size:12pt))))
      for h in query(<cczu-front>){row(h.location(),h.value,0)}
      let apps=query(<cczu-app>)
      let limit=apps.at(0,default:none)
      for h in query(heading).filter(x=>x.outlined and x.level<=3 and (limit==none or x.location().page() < limit.location().page())){row(h.location(),[#pre(h)#h.body],h.level - 1)}
      for a in apps{row(a.location(),[Appendix #a.value],0)}
    }
    new()
  }
  counter(page).update(1);[#metadata(none)<cczu-main>]
  counter(heading).update(0)
  let number(sel,n)=context{
    let all=query(sel);let cur=all.at(n - 1,default:none)
    let apps=query(<cczu-app>)
    if cur==none or apps.len()==0{n}else{
      let app=apps.filter(a=>a.location().page()<=cur.location().page()).at(-1,default:none)
      if app==none{n}else{
        let start=app.location().page()
        [#app.value#all.slice(0,calc.min(n,all.len())).filter(a=>a.location().page()>=start).len()]
      }
    }
  }
  let fs=figure.where(kind:image)
  let ts=figure.where(kind:table)
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:n=>number(fs,n))
  show figure.where(kind:table):set figure(supplement:[Table],numbering:n=>number(ts,n))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt,weight:"bold")
  show table:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:0pt)
  set figure.caption(separator:h(2em))
  set figure(gap:6pt)
  show figure.caption.where(kind: table): it => block(width: 100%, above: 0pt, below: 0pt, sticky: true, inset: (bottom: 4pt), it)
  set table(stroke:none,inset:(x:3pt,y:3pt),align:center+horizon)
  let translated(f,txt,lang)=context{
    if txt!=[]{
      [#metadata((loc:f.location(),text:txt))<cczu-caption-en>]
      cen([#lang #number(if lang=="Figure"{fs}else{ts},counter(if lang=="Figure"{fs}else{ts}).at(f.location()).first())#h(2em)#txt],
        n:10.5pt,f:latin-serif,w:"regular")
    }
  }
  let annotate(k)=block({
    set text(font:face,size:10.5pt)
    set par(first-line-indent:(amount:2em,all:true),leading:0pt,justify:true)
    if k.body.func()==align{k.body.body}else{k.body}
  })
  show figure.where(kind:image):f=>{
    show block.where(above:.35em):k=>if k.body.func()==align{annotate(k)}else{translated(f,k.body,"Figure")}
    show grid:x=>{
      show block.where(above:.35em):k=>block(above:4pt,k.body)
      x
    }
    block(below:10pt,f)
  }
  let chart(f)=context{
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    if hd==none or hd.func()!=table.header or t.children.any(x=>x.func()==table.hline){f}else{
      let cols=t.columns.len();let width=160mm;let rows=1+calc.ceil((t.children.len()-1)/cols)
      set table(stroke:(_,y)=>(bottom:if y==0{.6pt}else if y==rows - 1{1.5pt}else{none}))
      let idx=query(ts).position(g=>g.location()==f.location());let mark=label("cczu-table-first-"+str(if idx==none{0}else{idx}))
      show figure.caption: cap=>[#metadata(none)#mark#cap]
      show table.cell: cell=>context{
        let header-row=cell.y==0;let loc=query(mark).at(0,default:none);let first-page=if loc==none{f.location().page()}else{loc.location().page()}
        let continued=header-row and here().page()>first-page and f.caption!=none and f.numbering!=none
        let caption=if continued{block(width:width,above:0pt,below:0pt,cen([Table #number(ts,counter(ts).at(f.location()).first()) #f.caption.body (continued)],n:10.5pt,f:face,w:"regular"))}else{[]}
        let gap=if continued{measure(caption,width:width).height+8pt}else{0pt}
        block(width:width/cols,above:0pt,below:0pt,{
          if header-row and cell.x==0{if continued{place(top+left,pdf.artifact(caption))};place(top+left,dy:gap - 3pt,line(length:width,stroke:1.5pt))}
          if continued{v(gap,weak:false)};cell
        })
      }
      f
    }
  }
  show figure.where(kind:table):f=>{
    if f.caption==none or f.body.func()!=[].func(){chart(f)}
    else{
      let extra=f.body.children.last()
      show figure.caption.where(position:top):k=>[
        #k
        #{
          show block.where(above:.35em):x=>if x.body.func()!=align{translated(f,x.body,"Table")}
          extra
        }
      ]
      show block.where(above:.35em):x=>if x.body.func()==align{annotate(x)}
      chart(f)
    }
  }
  let es=math.equation.where(block:true)
  set math.equation(numbering:n=>[(#number(es,n))],number-align:right)
  show footnote.entry:set par(leading:0pt)
  show footnote.entry:set text(font:face,size:9pt)
  set footnote(numbering:n=>{
    let all=query(footnote)
    let current=all.at(n - 1,default:none)
    let i=if current==none{n}else{all.slice(0,calc.min(n,all.len())).filter(x=>x.location().page()==current.location().page()).len()}
    str(i)
  })
  slots.body
  if slots.bibliography!=none{new();title([References]);v(8pt)
    render-bib(slots.bibliography,size:12pt,leading:6pt)}
  if not meta.is_blind and "acknowledgements" in slots{new();title([Acknowledgements]);slots.acknowledgements}
  if "appendix" in slots{
    new()
    let a=slots.appendix;let groups=kids(a).filter(x=>x.func()==heading and x.depth==1)
    if groups.len()==0{[#metadata("A")<cczu-app>];title([Appendix A]);a}
    else{
      counter(heading).update(0)
      set heading(numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first())]}else{n.pos().map(str).join(".")})
      show heading.where(level:1):k=>{
        new()
        context{
          let a=numbering("A",counter(heading).at(k.location()).first())
          [#metadata(a)<cczu-app>]
          cen(pre(k));cen(k.body,n:14pt)
        }
      }
      let xs=kids(a);let k=xs.position(x=>x.func()==heading and x.depth==1)
      let prefix=xs.slice(0,k);let mark=prefix.enumerate().filter(((_,x))=>x.func()==(context []).func()).map(x=>x.first()).last(default:none)
      let anchor=if mark==none{()}else{(prefix.at(mark),)};let intro=if mark==none{prefix}else{prefix.slice(0,mark)+prefix.slice(mark+1)}
      (anchor+(xs.at(k),)+intro+xs.slice(k+1)).join()
    }
  }
  [#metadata(none)<cczu-end>]
}
