#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let name=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let names=if name==""{()}else{(name,)}
  let doctor=g("degree")=="doctor"
  let professional=g("degree")=="professional-master"
  let degree=if doctor{"博士"}else if professional{"专业硕士"}else{"硕士"}
  let duplex=doctor or g("printing")=="duplex"
  let sheet=(paper:"a4",margin:(left:35mm,right:30mm,top:45mm,bottom:40mm))
  let next()=pagebreak(weak:true)
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let children=seq(slots.body)
  let has-headings=children.any(x=>x!=none and x.func()==heading)
  let work=children.any(x=>x!=none and (x.func() in (heading,figure,math.equation,list,enum) or (x.func()==text and x.text.match(regex("\\S"))!=none)))
  let center-text(t,size:15pt,font:zh-serif,bold:false)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:0pt)
    text(t,font:font,size:size,weight:if bold{"bold"}else{"regular"})
  }))
  let continued=(page,last)=>if page>0{context{
    let t=query(selector(figure.where(kind:table)).before(here())).last(default:none)
    if t!=none and t.caption!=none{
      center-text([#t.supplement #numbering(t.numbering,..t.counter.at(t.location()))#h(.5em)#t.caption.body（续）],font:zh-sans,size:10.5pt)
      v(6pt)
    }
  }}
  show:oni-academic-defaults.with(continued:continued)
  show:oni-figures.with(layout:p=>{
    p.words
    if p.above{
      block(sticky:true,above:8pt,below:6pt,p.captions)
      p.body
    }else{
      p.body
      block(above:6pt,below:8pt,p.captions)
    }
    if p.note!=none{block(above:4pt,align(left,text(p.note,font:zh-serif,size:9pt)))}
    p.footnotes
  })
  set document(title:meta.title,author:names)
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:8pt,spacing:8pt)
  let note-mark(n)=context{
    let notes=query(footnote)
    let anchor=notes.find(f=>counter(footnote).at(f.location()).first()==n)
    let anchor-page=if anchor==none{here().page()}else{anchor.location().page()}
    let group=notes.filter(f=>f.location().page()==anchor-page)
    let idx=group.position(f=>counter(footnote).at(f.location()).first()==n)
    numbering("1",if idx==none{n}else{idx+1})
  }
  set footnote(numbering:note-mark)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  page(..sheet,header:none,footer:none,numbering:none,{
    set text(font:zh-sans,size:18pt)
    set par(first-line-indent:0pt,justify:false,leading:7pt)
    v(10mm)
    center-text([中国人民大学],size:26pt,font:zh-serif,bold:true)
    v(14mm)
    center-text(degree+"学位论文",size:24pt,font:zh-sans,bold:true)
    v(27mm)
    center-text(meta.title,size:18pt,font:zh-sans)
    if g("title_en")!=""{v(8mm);center-text(g("title_en"),size:18pt,font:latin-sans,bold:true)}
    if not meta.is_blind and (name!="" or g("supervisor")!=""){
      v(19mm)
      let vals=(([作　　者：],name),([指导教师：],g("supervisor")))
      align(center,block(width:126mm,grid(columns:(35mm,1fr),row-gutter:14pt,align:(left+top,left+top),..vals.map(((k,v))=>(k,v)).flatten())))
    }
    v(1fr)
    center-text(g("date"),size:18pt,font:zh-sans)
  })
  if not meta.is_blind and (name!="" or g("department")!="" or g("student_id")!=""){
    page(..sheet,header:none,footer:none,numbering:none,{
      set text(font:zh-fangsong,size:16pt)
      set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
      center-text([中国人民大学],font:zh-serif,size:26pt,bold:true)
      v(12pt)
      center-text(degree+"学位论文",font:zh-sans,size:22pt)
      v(18mm)
      let field(val,centered:true)=block(width:100%,stroke:(bottom:.5pt),inset:(x:3pt,bottom:3pt),align(if centered{center}else{left},val))
      grid(columns:(31mm,1fr),align:(left+top,left+top),row-gutter:8pt,
        [（中文题目）],field(meta.title,centered:false),
        [（英文题目）],field(text(g("title_en"),font:latin-serif),centered:false))
      v(26mm)
      let vals=(([作者学号：],g("student_id")),([作者姓名：],name),([所在学院：],g("department")),(if professional{[专业学位名称：]}else{[学科专业：]},g("major")),([导师姓名：],g("supervisor")),([论文主题词：],meta.keywords_list.join("；")),([论文提交日期：],g("date")))
      grid(columns:(37mm,1fr),column-gutter:2mm,row-gutter:12pt,align:(left+top,left+top),..vals.map(((k,v))=>(k,field(v))).flatten())
    })
  }
  if not meta.is_blind and (name!="" or has("declaration") or has("authorization")){
    page(..sheet,header:none,footer:none,numbering:none,{
      set text(size:14pt,font:zh-serif)
      set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt)
      center-text([独 创 性 声 明],size:21pt,font:zh-serif,bold:true)
      v(16pt)
      if has("declaration"){s("declaration")}else{
        [本人郑重声明：所呈交的论文是我个人在导师指导下进行的研究工作及取得的研究成果。尽我所知，除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写的研究成果，也不包含为获得中国人民大学或其他教育机构的学位或证书所使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示了谢意。]
      }
      let sign(k)={
        align(right,block(width:117mm,{
          set par(first-line-indent:0pt,leading:6pt,spacing:0pt)
          grid(columns:(auto,1fr,auto,1fr),column-gutter:2pt,align:(left+top,left+top,left+top,left+top),
            k,block(width:100%,height:1em,stroke:(bottom:.5pt)),
            [日期：],block(width:100%,height:1em,stroke:(bottom:.5pt)))
        }))
      }
      v(26pt)
      sign([论文作者（签名）：])
      v(38pt)
      center-text([关于论文使用授权的说明],size:21pt,font:zh-serif,bold:true)
      v(24pt)
      if has("authorization"){s("authorization")}else{
        [本人完全了解中国人民大学有关保留、使用学位论文的规定，即：学校有权保留送交论文的复印件，允许论文被查阅和借阅；学校可以公布论文的全部或部分内容，可以采用影印、缩印或其他复制手段保存论文。]
      }
      v(36pt)
      sign([论文作者（签名）：])
      v(28pt)
      sign([指导教师（签名）：])
    })
  }
  if not meta.is_blind and has("defense-decision"){
    page(..sheet,header:none,footer:none,numbering:none,s("defense-decision"))
  }
  if has("abstract") or has("abstract-en") or has-headings{
    set page(..sheet,header:none,footer:none,numbering:none)
    if has("abstract"){
      center-text([摘　要#if doctor and g("funding")!="" and not meta.is_blind{footnote(g("funding"))}],size:16pt,font:zh-sans)
      v(20pt)
      s("abstract")
      if meta.keywords_list.len()>0{v(12pt);[*关键词：* #meta.keywords_list.join("；")]}
      if has("abstract-en") or has-headings{next()}
    }
    if has("abstract-en"){
      set text(font:latin-serif,size:12pt,lang:"en")
      center-text([Abstract],size:16pt,font:latin-serif)
      v(20pt)
      s("abstract-en")
      if meta.keywords_en_list.len()>0{v(12pt);[*Key words:* #meta.keywords_en_list.join("; ")]}
      if has-headings{next()}
    }
    if has-headings{
      center-text([目　录],size:16pt,font:zh-sans)
      v(20pt)
      show outline.entry:set text(font:zh-serif,size:12pt)
      show outline.entry.where(level:1):set text(font:zh-sans,size:14pt,weight:"regular")
      show outline.entry:set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
      outline(title:none,depth:3,indent:1em)
      next()
      if meta.at("lists",default:true){
        context{
          let figs=query(figure.where(kind:image))
          let tabs=query(figure.where(kind:table))
          if figs.len()>0 or tabs.len()>0{
            center-text([图表索引],size:16pt,font:zh-sans)
            v(20pt)
            if figs.len()>0{outline(target:figure.where(kind:image),title:none,indent:0pt)}
            if tabs.len()>0{outline(target:figure.where(kind:table),title:none,indent:0pt)}
            next()
          }
        }
      }
    }
  }
  let head=block(width:100%,{
    let title=if g("running_title")!=""{g("running_title")}else{meta.title}
    center-text(title,size:10.5pt,font:zh-serif)
    v(2pt)
    line(length:100%,stroke:.5pt)
  })
  let folio=context{
    let n=counter(page).get().first()
    align(if duplex and calc.even(n){left}else{right},text(str(n),size:10.5pt,font:zh-serif))
  }
  set page(..sheet,header:if work{head}else{none},header-ascent:17mm,footer:if work{folio}else{none},numbering:if work{"1"}else{none})
  if work{counter(page).update(1)}
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    if n.len()==1{[第#n.first()章]}else{numbering("1.1",..n)}
  })
  show heading:set text(font:zh-sans,size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false,leading:8pt,spacing:0pt)
  show heading:set block(above:8pt,below:8pt,sticky:true)
  show heading.where(level:1):set text(size:18pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:50pt,below:50pt,sticky:true)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:2):set block(above:30pt,below:30pt,sticky:true)
  show heading.where(level:3):set block(above:10pt,below:10pt,sticky:true)
  let chapter-num(n)=[#counter(heading).get().first().#n]
  show figure.where(kind:image):set figure(supplement:[图],numbering:chapter-num,gap:6pt)
  show figure.where(kind:table):set figure(supplement:[表],numbering:chapter-num,gap:6pt)
  show figure:set block(above:8pt,below:8pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-sans,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:0pt)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(font:zh-serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  set table(inset:4pt,align:center+horizon)
  set math.equation(supplement:[式],numbering:n=>[(#chapter-num(n))],number-align:right)
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let first=true
  for x in children{
    if x==none{continue}
    if x.func()==heading and x.at("depth",default:1)==1{
      if not first{next()}
      first=false
      reset()
    }
    x
  }
  let end(t)={
    next()
    show heading:set text(font:zh-sans,size:12pt)
    show heading:set block(above:20pt,below:20pt,sticky:true)
    heading(t,numbering:none,outlined:true)
  }
  if has("bibliography"){
    end([参考文献])
    render-bib(slots.bibliography,size:12pt,leading:8pt,entry-spacing:8pt)
  }
  if has("appendix"){
    next()
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{[附录 #numbering("A",n.first())]}else{numbering("A.1",..n)}
    })
    show heading.where(level:1):set text(size:12pt)
    show heading.where(level:1):set block(above:20pt,below:20pt)
    let app-num(n)=numbering("A.1",calc.max(1,counter(heading).get().first()),n)
    show figure.where(kind:image):set figure(numbering:app-num)
    show figure.where(kind:table):set figure(numbering:app-num)
    set math.equation(numbering:n=>[(#app-num(n))])
    let parts=seq(s("appendix"))
    if not parts.any(x=>x!=none and x.func()==heading and x.at("depth",default:1)==1){heading([附录 A],numbering:none,outlined:true)}
    for x in parts{
      if x!=none and x.func()==heading and x.at("depth",default:1)==1{reset()}
      x
    }
  }
  if not meta.is_blind and has("publications"){end([攻读学位期间的科研成果]);s("publications")}
  if not meta.is_blind and has("acknowledgements"){end([致谢]);s("acknowledgements")}
}
