#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)={let v=meta.at(k,default:"");if v==none{""}else{v}}
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(x=>x.name)}
  let name=if names.len()==0{""}else{names.join("、")}
  let f=zh-serif+latin-serif
  let hface=zh-sans+latin-serif
  let sheet=(paper:"a4",margin:(x:27mm,y:26mm))
  let new()=pagebreak(weak:true)
  let blank()=page(..sheet,numbering:none,header:none,footer:none,[])
  let leaf(x)=page(..sheet,numbering:none,header:none,footer:none,{set par(spacing:0pt);x})
  let cen(t,n:18pt,f:hface,w:"bold")=align(center,{
    set par(first-line-indent:0pt,leading:7pt,spacing:0pt,justify:false)
    text(t,font:f,size:n,weight:w)
  })
  let solid(t)=block(width:100%,stroke:(bottom:.4pt),inset:(bottom:2pt),t)
  let fields(rows)=align(center,grid(columns:(31mm,71mm),row-gutter:9pt,column-gutter:3pt,align:left+horizon,
    ..rows.map(((k,v))=>(text(k,font:hface,size:12pt,weight:"bold"),cen(v,n:12pt))).flatten()))
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:f,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6pt,spacing:6pt)
  if not blind and g("cover_pdf")!=""{oni-embed-pdf-pages(g("cover_pdf"),pages:(1,))}
  leaf({
    v(1.05fr);cen([西　南　交　通　大　学]);v(8pt);cen([本科毕业设计（论文）])
    v(.62fr);cen(meta.title,n:22pt)
    if g("subtitle")!=""{v(6pt);cen(g("subtitle"),n:18pt)}
    if g("title_en")!=""{v(8pt);cen(upper(g("title_en")),n:22pt,f:latin-sans)}
    v(1.02fr)
    fields((("年　　级",g("grade")),..if blind{()}else{(("学　　号",g("student_id")),("姓　　名",name))},
      ("专　　业",g("major")),..if blind{()}else{(("指导教师",g("advisor")),)}))
    v(1fr)
    if g("date")!=""{cen(g("date"),n:12pt,f:f,w:"regular")}
    v(.25fr)
  });blank()
  if not blind{
    if g("integrity_pdf")!=""{oni-embed-pdf-pages(g("integrity_pdf"),pages:(1,))}
    else{leaf({
      v(32pt);cen([西南交通大学]);v(18pt);cen([本科毕业设计（论文）学术诚信声明])
      v(24pt)
      [本人郑重声明：所呈交的毕业设计（论文），是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的作品成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律结果由本人承担。]
      if g("ai_tool")!="" or g("ai_usage")!=""{
        v(14pt)
        if g("ai_tool")!=""{par([人工智能工具及版本：#g("ai_tool")])}
        if g("ai_usage")!=""{par([人工智能工具使用部分：#g("ai_usage")])}
      }
      v(.6fr);align(right,block(width:58mm,{
        set par(first-line-indent:0pt,justify:false)
        [作者签名：];v(22pt);[日期：　　　年　　月　　日]
      }));v(.4fr)
    })}
    if g("rights_pdf")!=""{oni-embed-pdf-pages(g("rights_pdf"),pages:(1,))}
    else{leaf({
      v(32pt);cen([西南交通大学]);v(18pt);cen([本科毕业设计（论文）版权使用授权书])
      v(24pt)
      [本毕业设计（论文）作者同意学校保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。本人授权西南交通大学可以将本毕业设计（论文）的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编本毕业设计（论文）。]
      v(16pt)
      [本论文属于：保密□，在　　　年解密后适用本授权书。]
      par([　　　　　　不保密□。]);par([（请在以上方框内打“√”）])
      v(.6fr)
      {
        set par(first-line-indent:0pt,justify:false)
        grid(columns:(1fr,1fr),row-gutter:16pt,
          [作者签名：],[指导教师签名：],[日期：　　年　　月　　日],[日期：　　年　　月　　日])
      }
      v(.4fr)
    })}
  }
  let header={
    cen([西南交通大学本科毕业设计（论文）],n:12pt);v(4pt);line(length:100%,stroke:.8mm)
  }
  let mode(loc)={
    let b=query(<swjt-body>).at(0,default:none)
    if b!=none and loc.page()>=b.location().page(){"1"}else{"I"}
  }
  let footer=context {
    let front=query(<swjt-first>).at(0,default:none);let front-end=query(<swjt-front-end>).at(0,default:none)
    let b=query(<swjt-body>).at(0,default:none);let p=here().page()
    if front!=none and p>=front.location().page() and (front-end==none or p<=front-end.location().page() or b!=none and p>=b.location().page()){
      cen([第#counter(page).display(mode(here()))页],n:10.5pt,f:f,w:"regular")
    }
  }
  set page(..sheet,header:context{
    let f=query(<swjt-first>).at(0,default:none);let e=query(<swjt-front-end>).at(0,default:none)
    let b=query(<swjt-body>).at(0,default:none);let p=here().page()
    if f!=none and p>=f.location().page() and (e==none or p<=e.location().page() or b!=none and p>=b.location().page()){header}
  },header-ascent:10mm,footer:footer,footer-descent:5mm)
  counter(page).update(1);[#metadata(none)<swjt-first>]
  if not blind{
    {
      set par(first-line-indent:0pt,leading:6pt,spacing:0pt,justify:false)
      cen([毕业设计（论文）任务书],n:16pt);v(12pt)
      grid(columns:(1fr,1fr,1fr),column-gutter:8pt,[班　级　#g("class_group")],[学生姓名　#name],[学　号　#g("student_id")])
      v(10pt)
      grid(columns:(1fr,1fr),column-gutter:8pt,[发题日期：#g("task_start")],[完成日期：#g("task_due")])
      v(8pt);solid([题　目　#meta.title]);v(13pt)
      let part(k,val)={
        block(sticky:true,k);v(5pt);block(width:100%,height:auto,if val==""{v(32pt)}else{text(val)});v(13pt)
      }
      part([1、本设计（论文）的目的、意义],g("task_purpose"))
      part([2、学生应完成的任务],g("task_work"))
      part([3、本设计（论文）与本专业的毕业要求达成度如何？（如在知识结构、能力结构、素质结构等方面有哪些有效的训练。）],g("task_outcomes"))
      new()
      [4、本设计（论文）各部分内容及时间分配（共 17 周）：]
      v(8pt)
      for (i,k) in ("一","二","三","四","五","评阅及答辩").enumerate(){
        let key="task_phase_"+str(i+1)
        grid(columns:(42mm,1fr),column-gutter:4pt,if i==5{[评阅及答辩]}else{[第#(k)部分]},solid(g(key)))
        v(9pt)
      }
      [备　注];v(6pt);g("task_note");v(15pt)
      grid(columns:(1fr,1fr),[指导教师：],[　　　年　　月　　日])
    }
  }
  let af(c,eng:false,keys:())={
    cen(if eng{[Abstract]}else{[摘　要]},f:if eng{latin-serif}else{hface})
    v(12pt)
    set text(font:if eng{latin-serif}else{f},lang:if eng{"en"}else{"zh"})
    c
    if keys.len()>0{v(12pt);block({
      set par(first-line-indent:0pt)
      text(if eng{[Key words: ]}else{[关键词：]},font:if eng{latin-serif}else{hface},weight:"bold")
      keys.join(if eng{"; "}else{"；"})
    })}
  }
  if "abstract" in slots{new();af(slots.abstract,keys:meta.keywords_list)}
  if "abstract-en" in slots{new();af(slots.at("abstract-en"),eng:true,keys:meta.keywords_en_list)}
  new();cen([目　录]);v(13pt)
  let num(..xs)={
    let a=xs.pos();let n=a.last()
    if a.len()==1{[第 #n 章]}else if a.len()<=4{numbering("1.1",..a)}
    else if a.len()==5{[#n.]}else{[（#n）]}
  }
  set heading(numbering:num)
  show heading:it=>{
    let n=it.level
    let s=(18pt,15pt,14pt,12pt).at(n - 1,default:12pt)
    set text(font:hface,size:s,weight:"bold")
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    if n<=3 or it.numbering==none{
      block(width:100%,sticky:true,above:if n==1{14pt}else{9pt},below:if n==1{14pt}else{7pt},{
        [#metadata(it.location())<swjt-dst>]
        align(if n==1{center}else{left},it)
      })
    }else{context {
      let p=numbering(it.numbering,..counter(heading).at(it.location()))
      text([#p #it.body],font:hface,size:s,weight:"bold")
      h(.65em)
    }}
  }
  show outline.entry:it=>context{
    let t=it.element.location()
    let a=query(<swjt-dst>).find(a=>a.value==t)
    let l=if a==none{t}else{a.location()}
    let i=it.level;let p=it.prefix()
    set text(font:if i==1{hface}else{f},size:12pt,weight:if i==1{"bold"}else{"regular"})
    set par(first-line-indent:0pt,spacing:5pt,leading:4pt,justify:false)
    link(l,block(width:100%,inset:(left:if i<=2{0pt}else{24pt}),[
      #if p!=none{[#p#h(.5em)]}#it.body()#h(.3em)#box(width:1fr,it.fill)#h(.2em)#numbering(mode(l),..counter(page).at(l))
    ]))
  }
  outline(title:none,depth:3)
  if "symbols" in slots{new();cen([物理量名称及符号表]);v(12pt);slots.symbols}
  [#metadata(none)<swjt-front-end>];pagebreak(to:"odd")
  counter(page).update(1);[#metadata(none)<swjt-body>]
  set figure.caption(separator:h(.65em))
  show figure.caption:set text(font:f,size:10.5pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:none,align:center+horizon,inset:4pt)
  show table:set text(font:f,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  show table:it=>{
    let a=it.children.at(0,default:none)
    if a!=none and a.func()==table.header and not it.children.any(x=>x.func()==table.hline){
      table(columns:(1fr,)*a.children.len(),table.header(table.hline(stroke:1.3pt),..a.children,table.hline(stroke:.7pt)),
        ..it.children.slice(1),table.hline(stroke:1.3pt))
    }else{it}
  }
  set math.equation(supplement:[式],number-align:right)
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(x)=x.func()==heading and x.depth==1
  let section(t,c)={new();heading(t,numbering:none);c}
  let series(xs,appendix:false)={
    let n=0
    let join=false
    let k=if appendix{xs.position(root)}else{none}
    let prefix=if k!=none and k>0{xs.slice(0,k)}else{()};let anchor=prefix.last(default:none)
    let anchored=anchor!=none and anchor.func()==(context {}).func()
    let seq=if k!=none{(if anchored{(anchor,)}else{()})+(xs.at(k),)+(if anchored{prefix.slice(0,-1)}else{prefix})+xs.slice(k+1)}else{xs}
    for (idx,a) in seq.enumerate(){
      if root(a){
        join=false
        new();n+=1
        counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
        if appendix{
          counter(heading).update(n - 1)
          let h=heading(a.body,numbering:k=>[附录 #numbering("A",k)],supplement:[节])
          let l=a.at("label",default:none)
          if l==none{h}else{[#h#l]}
          counter(heading).update((n,0))
        }else{a}
      }else{
        let i=calc.max(1,n)
        set figure(numbering:k=>numbering("1-1",i,k))
        set math.equation(numbering:k=>[(#numbering("1-1",i,k))])
        if a.func()==heading and a.depth>=4{
          let next=seq.slice(idx+1).find(x=>x.func() not in (parbreak,[ ].func(),(context none).func()))
          join=next!=none and next.func() in (text,emph,strong,link)
          if join{
            counter(heading).step(level:a.depth)
            let hold=a.at("label",default:none)
            if hold!=none{[#metadata(none)#hold]}
            h(-2em)
            context {
              let p=numbering(num,..counter(heading).get())
              text([#p #a.body],font:hface,size:12pt,weight:"bold")
              h(.65em)
            }
          }else{a}
        }else if a.func()==parbreak or a.func()==[ ].func(){
          if not join{a}
        }else{
          if a.func()!=(context none).func(){join=false}
          a
        }
      }
    }
  }
  series(nodes(slots.body))
  if "conclusion" in slots{section([结论],slots.conclusion)}
  if not blind and "acknowledgements" in slots{section([致谢],slots.acknowledgements)}
  if slots.bibliography!=none and slots.bibliography!=[]{
    section([参考文献],render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:0pt,hanging-indent:8mm))
  }
  let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if "appendix" in slots{pagebreak(weak:true);render-appendix(slots.appendix)}
}
