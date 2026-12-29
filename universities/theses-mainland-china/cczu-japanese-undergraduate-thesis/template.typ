#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show regex("[\\p{Latin}\\p{Nd}][\\p{Latin}\\p{Nd}\\p{M}]*"): set text(font:latin-serif)
  let g(k,d:"")=meta.at(k,default:d)
  let p(k)=if meta.is_blind{""}else{g(k)}
  let authors=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let face=zh-serif.filter(f=>f not in cjk-faces.ja.serif)
  let japanese=("MS Mincho",)+zh-serif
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
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set text(lang:"ja")
  leaf({
    set text(lang:"zh")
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
      ..field([题　　目],text(meta.title,font:japanese,size:14pt,lang:"ja")),..field([学　　生],authors.join("、")))
    v(12pt)
    grid(columns:(35mm,1fr,39mm,1fr),column-gutter:2pt,row-gutter:11pt,align:left+horizon,
      ..field([学　　院],if meta.is_blind{[]}else{[外国语学院]}),..field([专业班级],p("major_class")),
      ..field([校内指导教师],p("supervisor")),..field([专业技术职务],p("rank")),
      ..field([校外指导老师],p("external")),..field([专业技术职务],p("rank_ext")))
    v(1fr)
    if p("date")!=""{cen(p("date"),n:14pt)}
    v(10mm)
  },margin:(x:31.75mm,y:25.4mm))
  let num(..x)={
    let n=x.pos()
    if n.len()==1{[第#numbering("一",n.first())章]}else{(if n.first()==0{n.slice(1)}else{n}).map(str).join(".")}
  }
  let main(l)=query(<cczu-main>).any(q=>q.location().page()<=l.page())
  let folio(l)=if main(l){str(counter(page).at(l).first())}else{numbering("I",counter(page).at(l).first())}
  let foot()=context{
    cen(folio(here()),n:12pt,f:japanese,w:"regular")
  }
  let head()=context{
    if not meta.is_blind{cen([常州大学本科生毕业论文（设计）],n:12pt,w:"regular")}
  }
  let pre(k)=if k.numbering==none{[]}else{[#numbering(k.numbering,..counter(heading).at(k.location()))#h(1em)]}
  let title(x,listed:true)=heading(x,numbering:none,outlined:listed)
  let unnumbered-body(x)=x in ([はじめに],[初めに],[おわりに],[終わりに])
  set text(font:japanese,lang:"ja")
  set heading(numbering:num)
  show heading:k=>{
    let lv=k.level
    let h=context text([#pre(k)#k.body],font:japanese,size:if lv==1{14pt}else{12pt},weight:if lv<=3{"bold"}else{"regular"})
    if k.numbering==none and not unnumbered-body(k.body){cen(h,n:14pt)}else{block(width:100%,above:9pt,below:9pt,sticky:true,h)}
  }
  set page(..sheet,header:head(),header-ascent:5mm,footer:foot(),footer-descent:2mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots{
    [#metadata([要旨])<cczu-front>];v(36pt);cen(meta.title,f:japanese);v(24pt)
    [#strong[要旨]：#slots.abstract]
    if meta.keywords_list.len()>0{v(18pt);plain([#strong[キーワード]：#meta.keywords_list.join("、")])}
    new()
  }
  if g("abstract_zh")!="" or "abstract-zh" in slots or "abstract-en" in slots{
    [#metadata([摘要])<cczu-front>];v(36pt);cen(g("title_zh"));v(24pt)
    set text(font:face,lang:"zh")
    let cn-slots=(slots.at("abstract-zh",default:[]),slots.at("abstract-en",default:[])).filter(x=>x not in (none,[]))
    if g("abstract_zh")!=""{
      let a=g("abstract_zh").split("\n\n")
      [#strong[摘要]：#a.first()]
      for b in a.slice(1){par(b)}
      for c in cn-slots{parbreak();c}
    }else if cn-slots.len()>0{
      [#strong[摘要]：#cn-slots.first()]
      for c in cn-slots.slice(1){parbreak();c}
    }
    let ks=if g("keywords_zh")!=""{g("keywords_zh")}else if meta.keywords_en_list.len()>0{meta.keywords_en_list.join("、")}else{""}
    if ks!=""{v(18pt);plain([#strong[关键词]：#ks])}
    new()
  }
  let kids(c)=if c.func()==[].func(){c.children}else{(c,)}
  let full="abstract" in slots or "abstract-en" in slots or kids(slots.body).any(x=>x.func()==heading)
  if full{
    [#metadata([目　次])<cczu-front>];v(24pt);cen([目　　　次],f:japanese);v(24pt)
    context{
      let row=(k,lab,level)=>block(above:6pt,link(k,pad(left:level*18pt,
        text([#lab #box(width:1fr,repeat[.]) #folio(k)],font:japanese,size:12pt))))
      for h in query(<cczu-front>){row(h.location(),h.value,0)}
      let apps=query(<cczu-app>)
      let limit=apps.at(0,default:none)
      for h in query(heading).filter(x=>x.outlined and x.level<=3 and (limit==none or x.location().page() < limit.location().page())){row(h.location(),[#pre(h)#h.body],h.level - 1)}
      for a in apps{row(a.location(),[付録 #a.value],0)}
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
  show figure.where(kind:image):set figure(supplement:[図],numbering:n=>number(fs,n))
  show figure.where(kind:table):set figure(supplement:[表],numbering:n=>number(ts,n))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(font:japanese,size:10.5pt,weight:"bold")
  show table:set text(font:japanese,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:0pt)
  set figure.caption(separator:[：])
  set figure(gap:6pt)
  set table(stroke:none,inset:(x:3pt,y:3pt),align:center+horizon)
  let translated(f,txt,lang)=context{
    if txt!=[]{
      [#metadata((loc:f.location(),text:txt))<cczu-caption-en>]
      cen([#lang #number(if lang=="Figure"{fs}else{ts},counter(if lang=="Figure"{fs}else{ts}).at(f.location()).first())#h(2em)#txt],
        n:10.5pt,f:latin-serif,w:"regular")
    }
  }
  let annotate(k)=block({
    set text(font:japanese,size:10.5pt)
    set par(first-line-indent:(amount:2em,all:true),leading:0pt,justify:true)
    if k.body.func()==align{k.body.body}else{k.body}
  })
  show figure.where(kind:image):f=>{
    show block.where(above:.35em):k=>if k.body.func()==align{annotate(k)}else{translated(f,k.body,"Figure")}
    show grid:x=>{
      show block.where(above:.35em):k=>block(above:4pt,k.body)
      align(center,x)
    }
    block(below:10pt,f)
  }
  let chart(f)={
    show table:t=>{
      let row=t.children.at(0,default:none)
      if row!=none and row.func()==table.header and not t.children.any(x=>x.func()==table.hline){
        let r=table.cell(colspan:row.children.len(),inset:0pt,context if here().page() > f.location().page() and f.caption!=none{block(width:100%,inset:(bottom:5pt),{
          cen([Table #number(ts,counter(ts).at(f.location()).first()) #f.caption.body (continued)],n:10.5pt,f:face,w:"regular")
        })})
        table(columns:t.columns,table.header(r,table.hline(stroke:1.5pt),..row.children,table.hline(stroke:.6pt)),
          ..t.children.slice(1),table.hline(stroke:1.5pt))
      }else{t}
    }
    f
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
  show footnote.entry:set par(leading:1pt)
  let inline-notes(x)={
    if x.func()==footnote{inline-notes(x.body)}
    else if x.func()==[].func(){x.children.map(inline-notes).join()}
    else if x.func()==par{par(inline-notes(x.body))}
    else{x}
  }
  let has-inner-note(x)={
    if x.func()==footnote{true}
    else if x.func()==[].func(){x.children.any(has-inner-note)}
    else if x.func()==par{has-inner-note(x.body)}
    else{false}
  }
  let proper-notes(x)={
    if x.func()==footnote{
      if has-inner-note(x.body){footnote(inline-notes(x.body))}else{x}
    }else if x.func()==[].func(){x.children.map(proper-notes).join()}
    else if x.func()==par{par(proper-notes(x.body))}
    else{x}
  }
  show footnote.entry:set text(font:japanese,size:9pt)
  set footnote(numbering:"1")
  for h in kids(slots.body){
    if h.func()==heading and h.depth==1 and unnumbered-body(h.body){
      let item=heading(h.body,numbering:none,outlined:h.at("outlined",default:true))
      let label-ref=h.at("label",default:none)
      if label-ref==none{item}else{[#item#label-ref]}
    }else{proper-notes(h)}
  }
  if slots.bibliography not in (none,[]){new();title([参考文献]);v(18pt)
    let b=slots.at("bib_entries",default:())
    let jp=b.filter(e=>e.lang == "ja")
    let zh=b.filter(e=>e.lang == "zh")
    let other=b.filter(e=>e.lang != "ja" and e.lang != "zh")
    let rows=jp+zh+other
    let refs=if rows.len()==0{slots.bibliography}else{oni-bib-default(entries:rows.enumerate().map(pair=>{
      let e=pair.last()
      e.label=[\[#(pair.first()+1)\]]
      e
    }))}
    if rows.len()>0{slots.at("bib_manual", default: none)};render-bib(refs,size:12pt,leading:6pt)
  }
  if not meta.is_blind and "acknowledgements" in slots{new();title([謝　　　辞]);v(18pt);slots.acknowledgements}
  if "appendix" in slots{
    new()
    let a=slots.appendix;let groups=kids(a).filter(x=>x.func()==heading and x.depth==1)
    if groups.len()==0{[#metadata("A")<cczu-app>];title([付録 A]);a}
    else{
      counter(heading).update(0)
      set heading(numbering:(..n)=>if n.pos().len()==1{[付録 #numbering("A",n.pos().first())]}else{n.pos().map(str).join(".")})
      show heading.where(level:1):k=>{
        new()
        context{
          let a=numbering("A",counter(heading).at(k.location()).first())
          [#metadata(a)<cczu-app>]
          cen(pre(k));cen(k.body,n:14pt)
        }
      }
      let xs=kids(a);let k=xs.position(x=>x.func()==heading and x.depth==1)
      let prefix=xs.slice(0,k)
      let intro=prefix
      ((xs.at(k),)+intro+xs.slice(k+1)).join()
    }
  }

}
