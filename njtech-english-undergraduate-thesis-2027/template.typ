#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let g(k)=meta.at(k,default:"")
  let has(k)=k in slots and slots.at(k)!=[]
  let song=latin-serif.slice(0,-2)+zh-serif
  let sans=zh-sans+latin-serif
  let uniform=(left:25mm,right:20mm,top:25mm,bottom:20mm)
  let middle(c,s:16pt,face:song,w:"regular")=block(width:100%,sticky:true,{
    set text(font:face,size:s,weight:w,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:0pt,justify:false)
    align(center,c)
  })
  let ns(..a)={
    let n=a.pos();let k=n.len()
    if k==1{[Chapter #n.first()#h(.65em)]}else if k<=3{numbering("1.1",..n)}else if k==4{[#n.last().]}else{[(#n.last())]}
  }
  let pfoot(kind)=context align(center,move(dx:-2.5mm,text(counter(page).display(kind),font:song,size:10.5pt)))
  set document(title:meta.title,author:names)
  set text(font:song,size:12pt,lang:"en",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:2em,justify:true,leading:6pt,spacing:6pt)
  if not blind{
    set page(paper:"a4",margin:(x:23mm,top:49mm,bottom:22mm))
    align(center,image("wordmark.jpg",width:71mm,alt:"Nanjing Tech University"))
    v(1fr)
    let cohort=g("cohort_year")
    middle(if cohort==""{[毕业设计（论文）]}else{[#cohort 届毕业设计（论文）]},s:24pt,face:sans,w:"bold")
    v(1fr)
    let rows=(
      ([题　　目：],meta.title),([专　　业：],g("major")),([班　　级：],g("school_class")),
      ([姓　　名：],names.join("、")),([指导老师：],g("supervisor")),([起讫日期：],g("project_period"))
    )
    align(center,block(width:114mm,{
      set text(font:sans,weight:"bold",size:16pt)
      set par(first-line-indent:0pt,justify:false,leading:6pt)
      grid(columns:(29mm,1fr),row-gutter:15pt,..rows.filter(p=>p.last()!="").flatten())
    }))
    if g("cover_date")!=""{v(11mm);middle(g("cover_date"),s:16pt,face:sans)}
    set page(paper:"a4",margin:(x:32mm,top:49mm,bottom:28mm))
    middle([南京工业大学本科毕业设计（论文）原创性声明],s:18pt,face:sans,w:"bold")
    v(23mm)
    block(width:100%,{set par(leading:8pt);[本人郑重声明：所呈交的毕业设计（论文），是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的作品成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律结果由本人承担。]})
    v(15mm)
    text([作者签名：　　　　　　　日期：　　　年　　月　　日],size:12pt)
    v(31mm)
    middle([南京工业大学本科毕业设计（论文）使用授权声明],s:18pt,face:sans,w:"bold")
    v(23mm)
    block(width:100%,{set par(leading:8pt);[本学位论文作者完全了解学校有关保留、使用毕业设计（论文）的规定，同意学校保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。本人授权南京工业大学教务处可以将本毕业设计（论文）的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编毕业设计（论文）。]})
    v(15mm)
    block(width:100%,{
      set par(first-line-indent:0pt,leading:8pt)
      grid(columns:(1fr,1fr),row-gutter:8pt,[作者签名：],[指导教师签名：],
      [日期：　　　年　　月　　日],[日期：　　　年　　月　　日])
    })
  }
  set page(paper:"a4",margin:uniform,numbering:"I",footer:pfoot("I"),footer-descent:4mm)
  counter(page).update(1)
  let heading-show(it)={
    let k=it.level
    let size=if k==1{16pt}else if k==2{14pt}else{12pt}
    block(width:100%,sticky:true,above:if k==1{11pt}else{8pt},below:if k==1{9pt}else{5pt},{
      set par(first-line-indent:0pt,justify:false,leading:5pt)
      set text(size:size,font:song,weight:if k==2{"bold"}else{"regular"})
      if k==1{align(center,it)}else if k>=4{pad(left:2em,it)}else{it}
    })
  }
  set heading(numbering:ns)
  show heading:heading-show
  let abs-page(label,title,body,keys,en:false)={
    let face=if en{latin-serif}else{song}
    if title!=""{middle(title,s:16pt,face:face);v(11pt)}
    {show heading:it=>middle(it,s:16pt,face:face,w:"bold");heading(label,numbering:none)}
    v(12pt)
    if en{set text(font:latin-serif,lang:"en");body}else{set text(font:zh-serif+latin-serif,lang:"zh");body}
    if keys.len()>0{
      v(14pt)
      block(width:100%,{
        set par(first-line-indent:0pt,leading:6pt,justify:false)
        set text(font:face)
        [#strong(if en{[Key Words: ]}else{[关键词：]})#keys.join(if en{"; "}else{"；"})]
      })
    }
    pagebreak(weak:true)
  }
  if not blind and has("acknowledgements"){
    heading([Acknowledgements],numbering:none)
    slots.acknowledgements
    pagebreak(weak:true)
  }
  if slots.body!=[] or has("abstract") or has("abstract-en"){
    middle([Contents],s:16pt,w:"bold");v(8pt)
    show outline.entry:set text(size:12pt,font:song)
    show outline.entry:set par(first-line-indent:0pt,leading:4pt)
    show outline.entry.where(level:1):set block(above:5pt)
    outline(title:none,depth:3,indent:1.5em)
    pagebreak(weak:true)
  }
  if has("abstract-en"){
    abs-page([Abstract],meta.title,slots.at("abstract-en"),meta.keywords_en_list,en:true)
    if has("abstract"){abs-page([摘 要],g("title_zh"),slots.abstract,meta.keywords_list)}
  }else if has("abstract"){
    abs-page([Abstract],meta.title,slots.abstract,meta.keywords_list,en:true)
  }
  let h=context{
    let origin=query(<njtech-body-marker>).first(default:none)
    let p=if origin==none{1}else{here().page()-origin.location().page()+1}
    let prev=query(heading.where(level:1)).filter(x=>x.location().page()<=here().page()).last(default:none)
    let official=if calc.odd(p) and not blind{[南京工业大学本科生毕业设计（论文）]}
      else if prev!=none{
        if prev.numbering==none{prev.body}else{[#numbering(prev.numbering,..counter(heading).at(prev.location()))　#prev.body]}
      }else{[]}
    if official!=[]{
      align(center,text(official,font:song,size:9pt))
      v(3pt);line(length:100%,stroke:.5pt)
    }
  }
  set page(paper:"a4",margin:uniform,numbering:"1",header:h,header-ascent:10mm,footer:pfoot("1"),footer-descent:4mm)
  counter(page).update(1)
  [#metadata(none)<njtech-body-marker>]
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:image):f=>block(above:8pt,below:8pt,{
    f
  })
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(font:song,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:4pt))
  show table:set text(font:song,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt)
  show figure.where(kind:table):f=>context{
    let token=("njtech-table-start",f.location())
    show figure.caption.where(position:top):cap=>block(width:100%,sticky:true,{metadata(token);cap})
    let t=f.body.fields().at("children",default:(f.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    if f.caption==none or hd==none or hd.func()!=table.header or t.children.any(x=>x.func()==table.hline){f}
    else{
      let n=t.columns.len()
      let available=210mm - uniform.left - uniform.right
      let equal=t.columns.all(x=>x==auto)
      let tw=if equal{available}else{measure(t,width:available).width}
      let mark=numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))
      let last=calc.ceil((t.children.len()-1)/n)
      set table(stroke:(_,y)=>(bottom:if y==0{.4pt}else if y==last{.8pt}else{none}))
      show table.cell:cell=>context{
        let first=query(metadata).find(x=>x.value==token)
        let header=cell.y==0
        let continued=header and first!=none and here().page()>first.location().page()
        let cap=if continued{block(width:tw,above:0pt,below:0pt,align(right,[Table #mark (continued)]))}else{[]}
        let gap=if continued{measure(cap,width:tw).height+4pt}else{0pt}
        block(width:if equal{tw*cell.colspan/n}else{auto},above:0pt,below:0pt,{
          if header and cell.x==0{
            if continued{place(top+left,pdf.artifact(cap))}
            place(top+left,dy:gap,line(length:tw,stroke:.8pt))
          }
          if continued{v(gap,weak:false)}
          cell
        })
      }
      block(breakable:true,above:7pt,below:7pt,f)
    }
  }
  set math.equation(supplement:[Equation],numbering:"(1)",number-align:right)
  let notes=<njtech-endnote>
  let nc=counter("njtech-endnote")
  show footnote:f=>context {
    nc.step()
    context {
      let n=nc.get().first()
      let kn=label("njtech-note-"+str(n))
      let mk=label("njtech-note-marker-"+str(n))
      [#metadata((n:n,body:f.body))#notes#metadata(n)#mk#link(kn,super(str(n)))]
    }
  }
  show footnote.entry:_=>[]
  set footnote.entry(separator:[])
  show regex("[!-~]{50,}"):it=>it.text.clusters().chunks(10).map(x=>x.join("")).join(sym.zws)
  show figure:f=>if f.kind in ("theorem","proof","algorithm","lemma","definition"){block(above:8pt,below:8pt,f)}else{f}
  let items=slots.body.at("children",default:(slots.body,))
  let first=true
  for el in items{
    if el.func()==heading and el.depth==1{
      if not first{pagebreak(weak:true)}
      first=false
    }
    el
  }
  context{
    let all=query(notes)
    if all.len()>0 or has("notes"){
      pagebreak(weak:true)
      heading([Notes],numbering:none)
      for p in all{
        let e=p.value
        let kn=label("njtech-note-"+str(e.n))
        let mk=label("njtech-note-marker-"+str(e.n))
        block(width:100%,{set par(first-line-indent:0pt);[#link(mk,[#e.n.]) #e.body #kn]})
      }
      if has("notes"){slots.notes}
    }
  }
  if slots.bibliography!=none{
    pagebreak(weak:true);heading([References],numbering:none)
    render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:2pt)
  }
  if has("appendix"){
    pagebreak(weak:true)
    let items=slots.appendix.at("children",default:(slots.appendix,))
    let top(h)=h.func()==heading and h.depth==1
    let n=0
    if not items.any(top){heading([Appendix],numbering:none)}
    for el in items{
      if top(el){
        if n>0{pagebreak(weak:true)}
        n+=1
        let name=[Appendix #numbering("A",n)　#el.body]
        let anchor=el.at("label",default:none)
        if anchor==none{heading(name,numbering:none)}else{[#heading(name,numbering:none)#anchor]}
      }else{el}
    }
  }
}
