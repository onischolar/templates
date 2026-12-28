#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let keep-label(source,h) = {
    let tag=if source==none{none}else{source.at("label",default:none)}
    if tag==none{h}else{[#h#tag]}
  }
  let g(k, default: "") = meta.at(k, default: default)
  let review = meta.is_blind
  let full = [华南理工大学学士学位论文]
  let hei = latin-serif.slice(0,5)+zh-sans.slice(3)
  let centered(c,n,font:hei,weight:"regular") = align(center,text(c,size:n,font:font,weight:weight))
  let side(c) = page(paper:"a3",flipped:true,margin:25mm,header:none,footer:none,c)
  let author = if review {""}else{meta.authors.map(a=>a.name).join("、")}
  set document(title:meta.title,author:if review {()}else{meta.authors.map(a=>a.name)})
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:.82em,bottom-edge:.18em)
  set par(leading:8.2pt,spacing:8.2pt,first-line-indent:(amount:2em,all:true),justify:true)
  let wordmark = image("assets/wordmark.jpg",width:348.6pt)
  let field(k, value) = if value!="" {[#k：#value];parbreak()}
  side({
    set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:9pt)
    v(19pt);align(left,wordmark)
    v(1fr)
    align(right,block(width:48%,{
      text(meta.title,font:hei,size:22pt,weight:"bold");parbreak()
      if g("subtitle")!="" {v(8pt);text([——#g("subtitle")],font:hei,size:18pt,weight:"bold")}
      if not review {
        v(18pt)
        text(size:14pt)[华南理工大学设计学院#g("cohort")#g("major")]
        parbreak()
        field("学生姓名",author);field("指导老师",g("adviser"))
        field("校外副导师",g("external_adviser"));field("完成时间",g("submitted"))
      }
    }))
    v(1.2fr)
  })
  side({
    set par(first-line-indent:0pt,justify:false,leading:7pt)
    v(50pt);align(center,wordmark)
    v(30pt);centered([本科毕业设计说明书],42pt)
    v(1fr);centered(meta.title,22pt,weight:"bold")
    if not review {
      v(27pt)
      let entries=(([学　　院],g("school",default:"设计学院")),([专　　业],g("major")),
        ([学生姓名],author),([学生学号],g("student_id")),([指导教师],g("adviser")),
        ([校外副导师],g("external_adviser")),([提交日期],g("submitted"))).filter(pair=>pair.last()!="")
      align(center,block(width:90mm,text(size:15pt,grid(columns:(27mm,1fr),row-gutter:12pt,column-gutter:3mm,
        ..entries.map(((k,v))=>(k,block(stroke:(bottom:.5pt),inset:(bottom:2pt),width:100%,align(center,v)))).flatten()))))
    }
    v(0.9fr)
  })
  let statement(title,body)=side({
    v(36pt)
    align(center,block(width:190mm,{
      set text(size:14pt)
      set par(leading:7pt,spacing:7pt)
      centered([华南理工大学],22pt,weight:"bold")
      v(23pt);centered(title,22pt,weight:"bold");v(18pt)
      body
    }))
  })
  if not review and g("declaration")!="" {
    set page(paper:"a3",flipped:true)
    oni-embed-pdf-pages(g("declaration"),pages:range(1, calc.max(1, calc.floor(g("declaration_pages", default: 1))) + 1))
  } else {
    statement([学位论文原创性声明],{
      [本人郑重声明：所呈交的论文是本人在导师的指导下独立进行研究所取得的研究成果。除了文中特别加以标注引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写的成果作品。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律后果由本人承担。]
      v(17pt);[作者签名：　　　　　　　　　日期：　　 年　 月　 日]
    })
    statement([学位论文版权使用授权书],{
      [本学位论文作者完全了解学校有关保留、使用学位论文的规定，即：学校有权保存并向国家有关部门或机构送交论文的复印件和电子版，允许学位论文被查阅；学校可以公布学位论文的全部或部分内容，可以允许采用影印、缩印或其它复制手段保存、汇编学位论文。本人电子文档的内容和纸质论文的内容相一致。]
      v(17pt);[作者签名：　　　　　　　　　日期：　　 年　 月　 日]
      parbreak();[指导教师签名：　　　　　　　日期：　　 年　 月　 日]
      parbreak();[作者联系电话：　　　　　　　电子邮箱：]
    })
  }
  show heading: set text(font:hei,size:12pt)
  show heading: set par(first-line-indent:0pt,justify:false,leading:0pt)
  show heading: set block(above:0.5em,below:0.5em,sticky:true)
  show heading.where(level:1): set text(size:18pt)
  show heading.where(level:1): set align(center)
  show heading.where(level:2): set text(size:15pt)
  show heading.where(level:3): set text(size:14pt)
  let folio(fmt) = context align(center,text(size:10.5pt,counter(page).display(fmt)))
  let section(c,b,listed:true) = {
    pagebreak(weak:true)
    heading(c,numbering:none,outlined:listed);b
  }
  let keywords(word, values, sep, font:hei) = if values.len()>0 {
    v(18pt); block({set par(first-line-indent:0pt);text(word,font:font,weight:"bold");h(0.4em);values.join(sep)})
  }
  set page(paper:"a3",flipped:true,margin:25mm,numbering:"I",header:none,footer-descent:7mm,footer:folio("I"))
  counter(page).update(1)
  let abstract-page(c,b)={
    pagebreak(weak:true)
    v(17pt);pad(left:6.6mm,block(width:174mm,breakable:true,{heading(c,numbering:none);v(12pt);b}))
  }
  if "abstract" in slots {abstract-page([摘　　要],{slots.abstract;keywords([关键词：],meta.keywords_list,"；")})}
  if "abstract-en" in slots {
    show heading: set text(font:latin-serif)
    set text(font:latin-serif,lang:"en")
    abstract-page([Abstract],{slots.at("abstract-en");keywords([Keywords:],meta.keywords_en_list,"; ",font:latin-serif)})
  }
  {
    show outline.entry: it => {
      let c=if it.level==1 {hei}else{zh-serif}
      let z=if it.level==1 {14pt}else{12pt}
      block(above:z*.9,below:z*.9,{
        set text(font:c,size:z)
        set par(first-line-indent:0pt,justify:false,leading:z*.725,spacing:z*.725)
        link(it.element.location(),it.indented(it.prefix(),[
          #it.body()#h(.35em)#box(width:1fr,it.fill)#h(.35em)#text(font:zh-serif,size:12pt,it.page())
        ]))
      })
    }
    section([目　　录],outline(depth:3,title:none,indent:1em))
  }
  if g("automatic_lists")==true {
    section([插图清单],outline(target:figure.where(kind:image),title:none))
    section([表格清单],outline(target:figure.where(kind:table),title:none))
  } else if "figures-list" in slots {section([图表清单],slots.at("figures-list"))}
  if "symbols" in slots {section([主要符号表],slots.symbols)}
  pagebreak(weak:true)
  let tick(label) = [#metadata(label) <scut-running>]
  let running = context {
    let p=here().page()
    if query(<scut-no-header>).any(t=>t.location().page()<=p) { return }
    let headings=query(<scut-running>).filter(t=>t.location().page()<=p)
    if headings.len()>0 {
      centered(if calc.odd(counter(page).get().first()) {headings.last().value} else {full},10.5pt,font:zh-serif)
      v(4.8mm);line(length:100%,stroke:1pt)
    }
  }
  set page(numbering:"1",footer:folio("1"),header:running,header-ascent:0mm)
  counter(page).update(1);counter(heading).update(0)
  let plain(c) = if c.func()==text {c.at("text",default:"")} else {c.at("children",default:()).fold("",(a,b)=>a+plain(b))}
  let info(c) = g("caption_details",default:(:)).at(plain(c),default:(:))
  show figure.caption: cap => {
    let source=info(cap.body).at("source",default:"")
    if source=="" {cap}
    else {align(center,[#cap.supplement #context cap.counter.display(cap.numbering)#h(.5em)#cap.body#super(source)])}
  }
  show figure.where(kind:image): fig => {
    show regex("\\([a-z]\\)"): m => m.text.slice(1)
    let notes=if fig.caption==none {()}else{info(fig.caption.body).at("notes",default:())}
    if notes.len()==0 {fig}
    else {
      show image: pic => {pic;v(3pt);align(center,text(size:10.5pt,notes.join("；")))}
      fig
    }
  }
  show figure.caption: set text(size:10.5pt)
  show figure.caption: set par(first-line-indent:0pt,leading:2pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show table: set text(size:10.5pt)
  show table: set par(first-line-indent:0pt)
  set table(stroke:none,align:center+horizon)
  show figure.where(kind:table): fig => {
    show table: t => {
      let h=t.children.first()
      if h.func()==table.header and fig.numbering!=none and fig.caption!=none and not t.children.any(x=>x.func()==table.hline) {
        let cont=context if here().page()>fig.location().page() {block(width:100%,inset:(bottom:5pt),{
          let n=counter(figure.where(kind:table)).at(fig.location()).first()
          centered([表 #numbering(fig.numbering,n) #fig.caption.body（续）],10.5pt,font:zh-serif)
        })}
        let units=if fig.caption==none {""}else{info(fig.caption.body).at("units",default:"")}
        let unitrow=if units=="" {()}else{(table.cell(colspan:t.columns.len(),align:right,inset:(right:4pt,top:2pt,bottom:2pt),[(#units)]),)}
        table(columns:t.columns,align:t.align,table.header(table.cell(colspan:t.columns.len(),inset:0pt,cont),
          ..unitrow,table.hline(stroke:1pt),..h.children,table.hline(stroke:.6pt)),..t.children.slice(1),table.hline(stroke:1pt))
      }else{t}
    };fig
  }
  show link: it => {
    show super: mark => {
      let lift=-5.4pt
      box(inset:(x:1.8pt),text(mark.body,size:12pt,baseline:lift,font:latin-serif))
    }
    it
  }
  set footnote(numbering:n=>[注#n])
  let is-end=g("endnotes")==true
  let en-counter=counter("scut-endnote")
  show footnote.entry: note => if is-end {[]} else {note}
  show footnote: note => if not is-end {note} else {
    en-counter.step()
    context {
      let n=en-counter.get().first()
      [#metadata((n,note.body)) <scut-note-source>]
      link(label("scut-note-end-"+str(n)),super([注#n]))
    }
  }
  let endnote-section = context {
    let items=query(<scut-note-source>)
    if items.len()>0 {
      pagebreak(weak:true)
      heading(numbering:none,[注释])
      for q in items {
        let (n, b)=q.value
        [#metadata(n) #label("scut-note-end-"+str(n))]
        block({set par(first-line-indent:0pt);link(q.location(),[注#n]);h(1em);b})
      }
    }
  }
  let body-section(c,b,source:none) = {pagebreak(weak:true);tick(c);v(9pt);keep-label(source,heading(c,numbering:none));b}
  let layout(doc, app:false) = {
    let humanity=g("humanities")==true and not app
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let lvl1(x)=x.func()==heading and x.depth==1 and x.at("outlined",default:true)
    let put(run,i) = {
      let f(n)=numbering(if app{"A-1"}else{"1-1"},i,n)
      set heading(numbering:(..a)=>{
        let suffix=a.pos().slice(1)
        if humanity and suffix.len()==1 { [（#numbering("一",suffix.last())）] }
        else if humanity and suffix.len()>1 { [#suffix.last()、] }
        else { numbering(if app{"A.1"}else{"1.1"},i,..suffix) }
      })
      show figure.where(kind:image):set figure(numbering:f,supplement:[图])
      show figure.where(kind:table):set figure(numbering:f,supplement:[表])
      set math.equation(numbering:n => [(#f(n))],supplement:[式])
      run.join()
    }
    if app{
      let k=items.position(lvl1)
      if k!=none{
        let last=items.slice(0,k).enumerate().filter(((_,x))=>x not in ([],[ ]) and x.func()!=parbreak).map(x=>x.first()).last(default:none)
        let at=if last!=none and items.at(last).func()==(context []).func(){last}else{k}
        items=items.slice(at,k)+(items.at(k),)+items.slice(0,at)+items.slice(k+1)
      }
    }
    let run=();let i=0
    if not items.any(lvl1) and app { i=1;counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);tick([附录 A]);heading(numbering:none,[附录 A]);counter(heading).update((1,0)) }
    for x in items {
      if lvl1(x) {
        put(run,calc.max(1,i));run=()
        let concluding=not app and plain(x.body)=="结论"
        if not concluding {i+=1}
        counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
        if app{pagebreak(weak:true);tick([附录 #numbering("A",i)　#x.body]);v(9pt);counter(heading).update(i - 1);{let h=heading(x.body,numbering:k=>[附录 #numbering("A",k)],supplement:[节]);let tag=x.at("label",default:none);if tag==none{h}else{[#h#tag]}}}else{body-section(if concluding {x.body} else if app {[附录 #numbering("A",i)　#x.body]} else if humanity {[#numbering("一",i)、#x.body]} else {[第#numbering("一",i)#[]章　#x.body]},[],source:x)}
        if not concluding {counter(heading).update((i,0))}
      } else {run.push(x)}
    }
    put(run,calc.max(1,i))
  }
  layout(slots.body)
  if is-end { endnote-section }
  if "conclusions" in slots {body-section([结论],slots.conclusions)}
  
  if slots.bibliography != none and slots.bibliography != [] {body-section([参考文献],render-bib(slots.bibliography,size:12pt,leading:8.2pt,entry-spacing:8.2pt))}
  if "appendix" in slots {pagebreak(weak:true);layout(slots.appendix,app:true)}
  if not review and "acknowledgements" in slots {body-section([致谢],slots.acknowledgements)}
}
