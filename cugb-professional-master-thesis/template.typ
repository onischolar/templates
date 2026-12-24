#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let pro=true
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let phd=not pro and g("doctoral")==true
  let names=if blind{()}else{meta.authors.map(x=>x.name)}
  let private(k)=if blind{""}else{g(k)}
  let school="中国地质大学（北京）"
  let degree=if phd{"博士学位论文"}else if pro{"专业硕士学位论文"}else{"硕士学位论文"}
  let face=latin-serif+zh-serif
  let sans=latin-serif.slice(0, -2) + zh-sans
  let paper=(paper:"a4",margin:(top:25mm,left:25mm,right:20mm,bottom:20mm))
  let col=if phd{rgb("#fff3ca")}else if pro{white}else{rgb("#c5d9e8")}
  let leaf(c,fill:none)=page(..paper,header:none,footer:none,numbering:none,fill:fill,c)
  let cen(c,n:16pt,f:sans,w:"bold")=align(center,{
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:0pt)
    text([#c],size:n,font:f,weight:w)
  })
  let fields(rows,columns:(38mm,1fr),f:face,n:16pt)=grid(columns:columns,row-gutter:9pt,column-gutter:5pt,align:left+horizon,
    ..rows.map(((k,v))=>(text(k,font:f,size:n),block(width:100%,inset:(bottom:3pt),stroke:(bottom:.4pt),
      text([#v],font:f,size:n)))).flatten())
  let writefields(rows)=context{
    let n=16pt;let c1=36mm;let c2=28mm;let avail=(149mm - c1 - c2 - 15pt)/2
    let key(k)=text(k,font:face,size:n,weight:"bold")
    let val(v)=block(width:100%,inset:(bottom:3pt),stroke:(bottom:.4pt),text(v,font:face,size:n))
    let items=()
    for i in range(0,rows.len(),step:2){
      let (k,v)=rows.at(i);let next=rows.at(i+1,default:none)
      if next==none{items+=(key(k),grid.cell(colspan:3,val(v)))}
      else{
        let (k2,v2)=next
        if measure(text(v,size:n),width:avail).height>2.4*n or measure(text(v2,size:n),width:avail).height>2.4*n{
          items+=(key(k),grid.cell(colspan:3,val(v)),key(k2),grid.cell(colspan:3,val(v2)))
        }else{items+=(key(k),val(v),key(k2),val(v2))}
      }
    }
    grid(columns:(c1,1fr,c2,1fr),row-gutter:9pt,column-gutter:5pt,align:left+top,..items)
  }
  let new()=pagebreak(weak:true)
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(x)=x.func()==heading and x.depth==1
  let chapter(..p)=numbering("1.1",..p.pos())
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  leaf({
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    grid(columns:(1fr,1fr),[分类号　#g("class_code")],align(right,[密级　#g("classification")]))
    v(.55fr);cen(if pro{"中 国 地 质 大 学（北京）"}else{school},n:26pt,f:face)
    v(12pt);cen(degree,n:36pt);v(.9fr)
    cen(meta.title,n:26pt,f:face)
    v(.85fr)
    if pro{
      pad(x:8mm,writefields((("研 究 生",names.join("、")),("学　号",private("student_id")),
        ("专业学位类别",g("degree")),("专　业",g("major")),("校内导师",private("advisor")),("产业导师",private("coadvisor")),
        ("学习方式",g("mode")))))
    }else{
      align(center,block(width:118mm,fields((("学　号：",private("student_id")),("研 究 生：",names.join("、")),
        ("专　业：",g("major")),("研究方向：",g("research")),("指导教师：",private("advisor")),
        ..(if private("coadvisor")!=""{(("副指导教师：",private("coadvisor")),)}else{()})))))
    }
    v(.65fr);cen(g("date"),n:15pt,f:face)
  },fill:col)
  leaf({
    set par(first-line-indent:0pt,justify:false)
    v(.45fr);cen([A Dissertation Submitted to],n:16pt,f:latin-serif)
    let title=if pro{"Master of Professional Degree"}else if phd{"Doctoral Degree"}else{"Master Degree"}
    cen([China University of Geosciences for #title],n:16pt,f:latin-serif)
    v(1fr);cen(g("title_en"),n:16pt,f:latin-serif);v(1.2fr)
    let r=((if phd{"Ph.D. Candidate:"}else{"Master Candidate:"},private("student_en")),)
    let r=if pro{r+(("Professional Degree:",g("degree_en")),)}else{r+(("Major:",g("major_en")),("Study Orientation:",g("research_en")))}
    fields(r+(("Dissertation Supervisor:",private("advisor_en")),..(if pro or private("coadvisor_en")!=""{(("Associate Supervisor:",private("coadvisor_en")),)}else{()})),f:latin-serif,columns:(63mm,1fr))
    v(1fr);cen([China University of Geosciences (Beijing)],n:16pt,f:latin-serif)
  })
  if not blind{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{leaf({
      v(18mm);cen([声　明],n:22pt);v(12pt)
      [本人声明所呈交的论文是我个人在导师指导下进行的研究工作及取得的研究成果。尽我所知，除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得中国地质大学或其它教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示了谢意。]
      v(11mm);align(right,[签　名：＿＿＿＿＿＿　日　期：＿＿＿＿＿＿])
      v(17mm);cen([关于论文使用授权的说明],n:18pt);v(12pt)
      [本人完全了解中国地质大学有关保留、使用学位论文的规定，即：学校有权保留送交论文的复印件，允许论文被查阅和借阅；学校可以公布论文的全部或部分内容，可以采用影印、缩印或其他复制手段保存论文。]
      if phd{parbreak();[□公开　□保密（＿＿年）（保密的论文在解密后应遵守此规定）]}
      else{[延期公开的论文在到期公开后应遵守此规定。]}
      v(12mm);align(right,[签　名：＿＿＿＿　导师签名：＿＿＿＿　日　期：＿＿＿＿])
    })}
    if g("spine")==true{
      leaf(align(center+horizon,block(height:197mm,width:16mm,{
        for c in meta.title.clusters(){cen(c,n:15pt,f:zh-fangsong,w:"regular")}
        v(1fr)
        for c in names.join("、").clusters(){cen(c,n:15pt,f:zh-fangsong,w:"regular")}
      })),fill:col)
    }
  }
  let foot=context cen(counter(page).display("1"),n:10.5pt,f:latin-serif,w:"regular")
  let hdr=context{
    let h=query(heading.where(level:1)).filter(x=>x.location().page()<=here().page()).at(-1,default:none)
    let t=if calc.odd(counter(page).get().first()){
      [#school#(if pro{"工程硕士学位论文"}else{degree})]
    }else if h!=none{
      if h.numbering==none{h.body}else{[#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]}
    }else{[]}
    cen(t,n:10.5pt,f:face,w:"regular")
  }
  set heading(numbering:chapter)
  show heading:it=>{
    let l=it.level
    set text(font:sans,weight:"bold",size:if it.numbering==none and l==1{22pt}else{(15pt,14pt,14pt,12pt).at(l - 1,default:12pt)})
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    align(if l==1{center}else{left},block(sticky:true,below:if l==1{18pt}else{4pt},it))
  }
  let section(t,c,track:true)={new();heading(t,numbering:none,outlined:track);c}
  let kw(t,x,sep)=if x.len()>0{v(6pt);block({set par(first-line-indent:0pt);strong(t);x.join(sep)})}
  let ap-title(letter,c)=if c==[]{[附录]}else{[附录 #letter　#c]}
  let chapters=nodes(slots.body)
  set page(..paper,footer:foot,footer-descent:35%,numbering:none)
  counter(page).update(1)
  if "abstract" in slots{section(if phd{[中文摘要]}else{[摘要]},{
    slots.abstract;kw([关键词：],meta.keywords_list,"，")
  })}
  if "abstract-en" in slots{
    set text(font:latin-serif,lang:"en")
    section([Abstract],{slots.at("abstract-en");kw([Key words: ],meta.keywords_en_list,", ")})
  }
  if chapters.any(root){
    show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
      #it.body() #box(width:1fr,it.fill) #context counter(page).at(it.element.location()).first()
    ]))
    section([目　录],{set text(size:12pt);set par(first-line-indent:0pt,leading:6pt,spacing:0pt)
      outline(title:none,depth:3,indent:1em)
    },track:false)
  }
  if "symbols" in slots{section([符号和缩略词注释表],slots.symbols)}
  new()
  set page(..paper,header:if chapters.any(root){hdr}else{none},header-ascent:6.3mm,footer:foot,footer-descent:35%,numbering:none)
  counter(page).update(1)
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>context{
    let token=("cugb-table-start",f.location())
    show figure.caption.where(position:top):cap=>block(width:100%,sticky:true,{metadata(token);cap})
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context{
          let anchor=query(metadata).find(x=>x.value==token)
          if anchor!=none and here().page()>anchor.location().page() and f.numbering!=none{
            cen([续表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))],n:10.5pt,f:face);v(4pt)
          }
        })
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1.5pt),..h.children.map(x=>strong(x)),
          table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1.5pt))
      }else{it}
    }
    f
  }
  show quote.where(block:true):set text(font:zh-kai)
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:6.09pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  set footnote.entry(separator:line(length:25%,stroke:.5pt))
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,justify:true)
  set footnote(numbering:i=>context {
    let ns=query(footnote)
    let n=ns.at(i - 1,default:none)
    let j=if n==none{1}else{ns.slice(0,i).filter(x=>x.location().page()==n.location().page()).len()}
    if j<=20{("①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳".clusters()).at(j - 1)}else{str(j)}
  })
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
  }
  let series(xs,appendix:false)={
    let j=0
    let k=if appendix{xs.position(root)}else{none}
    let prefix=if k!=none and k>0{xs.slice(0,k)}else{()}
    let anchor=prefix.last(default:none)
    let anchored=anchor!=none and anchor.func()==(context {}).func()
    if anchored{anchor}
    if appendix and not xs.any(root){new();reset();j=1;heading(ap-title("A",[]),numbering:none)}
    for x in (if k!=none{xs.slice(k)}else{xs}){
      if root(x){
        new();reset();j+=1
        if appendix{
          let h=heading(ap-title(numbering("A",j),x.body),numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((j,0))
          if j==1{for q in (if anchored{prefix.slice(0,-1)}else{prefix}){set figure(numbering:k=>numbering("A-1",1,k));set math.equation(numbering:k=>[(#numbering("A-1",1,k))]);q}}
        }else{x}
      }else{
        let k=calc.max(1,j)
        let pat=if appendix{"A-1"}else{"1-1"}
        set heading(numbering:if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:i=>numbering(pat,k,i))
        set math.equation(numbering:i=>[(#numbering(if appendix{"A-1"}else{"1-1"},k,i))])
        x
      }
    }
  }
  series(chapters)
  if slots.bibliography!=none and slots.bibliography!=[]{
    section([参考文献],{
      let entries=slots.bib_entries;if entries.len()==0{render-bib(slots.bibliography,size:10.5pt,leading:5.3pt,entry-spacing:0pt)}
      else{render-bib(slots.bibliography,size:10.5pt,
        leading:2.6pt,entry-spacing:0pt,hanging-indent:2em)}
    })
  }
  if not blind and "acknowledgements" in slots{section([致谢],slots.acknowledgements)}
  if "appendix" in slots or (not blind and ("publications" in slots or "biography" in slots)){
    if "appendix" in slots{series(nodes(slots.appendix),appendix:true)}
    if not blind and "publications" in slots{section([学术成果],slots.publications)}
    if not blind and "biography" in slots{section([个人简历],slots.biography)}
  }
}
