#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k,d:"")=meta.at(k,default:d)
  let blind=meta.is_blind
  let private(k)=if blind{""}else{g(k)}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let margin=(x:31.7mm,y:25.4mm)
  let new()=pagebreak(weak:true)
  let mid(c,n:12pt,font:zh-serif,weight:"regular",pitch:23.3pt)={
    set text(font:font,size:n,weight:weight,top-edge:n,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:calc.max(4pt,pitch - n),spacing:0pt,justify:false)
    align(center,c)
  }
  let leaf(c)=page(paper:"a4",margin:margin,header:none,footer:none,numbering:none,c)
  let head(c)=mid(c,n:10.5pt,pitch:16pt)
  let folio(p)=context mid(counter(page).display(p),n:10.5pt,font:latin-serif,pitch:16pt)
  let field(c)=block(width:100%,stroke:(bottom:.65pt),inset:(bottom:3pt),c)
  let dual=g("dual_degree",d:false)
  set document(title:meta.title,author:names)
  set text(font:zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:11.3pt,spacing:11.3pt,justify:true)
  leaf({
      set par(first-line-indent:0pt,leading:6pt,spacing:0pt,justify:false)
      v(.43fr)
      mid([南 开 大 学],n:if dual{48pt}else{56pt},font:zh-serif,weight:"bold",pitch:62pt)
      v(12pt)
      mid([本科生毕业论文（设计）],n:if dual{18pt}else{22pt},pitch:29pt)
      if dual{v(5pt);mid([（双学位专用）],n:18pt)}
      v(.55fr)
      set text(font:zh-kai,size:16pt,top-edge:16pt,bottom-edge:0pt)
      let ttl=(([中文题目：],meta.title),([外文题目：],g("title_en")))
      grid(columns:(90pt,1fr),column-gutter:5pt,row-gutter:14pt,align:left+top,
        ..ttl.map(((k,v))=>(k,field([#v]))).flatten())
      v(.57fr)
      let items=((([学　　号：],private("student_id")),([姓　　名：],names.join("、")),([年　　级：],private("cohort")),
        ([专　　业：],private("major")),([系　　别：],private("department")),([学　　院：],g("school"))) +
        (if dual{(([双修专业：],private("dual_major")),([双修院系：],private("dual_school")))}else{()}) +
        (([指导教师：],if blind{[]}else{(g("advisor"),g("advisor_other")).filter(x=>x!="").map(t=>[#t]).join(linebreak())}),([完成日期：],private("completed"))))
      align(center,block(width:130mm,grid(columns:(96pt,1fr),column-gutter:6pt,row-gutter:9pt,
        align:left+horizon,..items.map(((k,v))=>(k,field([#v]))).flatten())))
      v(.62fr)
    })
  if not blind{
    if g("statement_pdf")!=""{
      oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))
    }else{
      leaf({
        v(34pt)
        set par(leading:10pt,spacing:10pt)
        mid([关于南开大学本科生毕业论文（设计）的声明],n:16pt,font:zh-sans,weight:"bold")
        v(24pt)
        [本人郑重声明：所呈交的学位论文，是本人在指导教师指导下，进行研究工作所取得的成果。除文中已经注明引用的内容外，本学位论文的研究成果不包含任何他人创作的、已公开发表或没有公开发表的作品内容。对本论文所涉及的研究工作做出贡献的其他个人和集体，均已在文中以明确方式标明。本学位论文原创性声明的法律责任由本人承担。]
        v(24pt)
        align(right,block([学位论文作者签名：　　　　　　　　　#linebreak()年　　月　　日]))
        v(18pt)
        [本人声明：该学位论文是本人指导学生完成的研究成果，已经审阅过论文的全部内容，并能够保证题目、关键词、摘要部分中英文内容的一致性和准确性。]
        v(24pt)
        align(right,block([学位论文指导教师签名：　　　　　　　　#linebreak()年　　月　　日]))
      })
    }
  }
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let chapter(x)=x.func()==heading and x.at("depth",default:x.at("level",default:1))==1
  let fol(p)=context mid(counter(page).display(p),n:9pt,font:latin-serif,pitch:14pt)
  let body=nodes(slots.body)
  let face=latin-serif+zh-serif
  let heading-face=latin-serif.slice(0,-2)+zh-sans
  let label-front(t)=[#metadata(t)<nku-computing-front>]
  let live-front=context{
    let h=query(<nku-computing-front>).filter(c=>c.location().page()<=here().page()).at(-1,default:none)
    if h!=none{head(h.value);v(2pt);line(length:100%,stroke:.5pt)}
  }
  set text(font:face,size:12pt,top-edge:12pt,bottom-edge:0pt)
  let num(..q)={
    let ls=q.pos()
    if ls.len()==1{[第#numbering("一",ls.last())章#h(.45em)]}
    else if ls.len()==2{[第#numbering("一",ls.last())节#h(.45em)]}
    else{numbering("1.1",..ls)}
  }
  set heading(numbering:num)
  show heading:it=>{
    let l=it.level
    let a=it.body in ([摘要],[Abstract])
    let shown=if it.body==[摘要]{[摘　　要]}else if it.body==[目录]{[目　　录]}else{it}
    let n=if a{14pt}else{(16pt,15pt,14pt,12pt).at(l - 1,default:12pt)}
    set text(font:if it.body==[Abstract]{latin-serif}else{heading-face},size:n,weight:"bold")
    set par(first-line-indent:0pt,leading:8pt,spacing:0pt,justify:false)
    align(if l<=2{center}else{left},block(sticky:true,above:11pt,below:11pt,shown))
  }
  let sec(t,c)={
    new();label-front(t);heading(t,numbering:none);c
  }
  let tag-words(h,q,en:false)=if q.len()>0{
    v(9pt);block({
      set par(first-line-indent:0pt,justify:false)
      grid(columns:(auto,1fr),column-gutter:2pt,align:top,
        text(h,font:if en{latin-serif}else{heading-face},weight:"bold"),q.join(if en{"; "}else{"；"}))
    })
  }
  set page(paper:"a4",margin:margin,header:live-front,header-ascent:22pt,footer:fol("I"),footer-descent:10pt,numbering:none)
  counter(page).update(1)
  if "abstract" in slots{sec([摘要],{slots.abstract;tag-words([关键词：],meta.keywords_list)})}
  if "abstract-en" in slots{sec([Abstract],{
    set text(font:latin-serif,lang:"en");slots.at("abstract-en");tag-words([Key Words: ],meta.keywords_en_list,en:true)
  })}
  let fol-at(loc)={
    let m=query(<nku-computing-main>).at(0,default:none)
    numbering(if m!=none and loc.page()>=m.location().page(){"1"}else{"I"},..counter(page).at(loc))
  }
  if body.any(chapter){
    show outline.entry:it=>link(it.element.location(),block(below:5pt,{
      set text(font:face,size:(15pt,14pt,12pt).at(it.level - 1,default:12pt))
      set par(first-line-indent:0pt,leading:6pt,spacing:0pt,justify:false)
      it.indented(it.prefix(),[#it.body()#h(.25em)#box(width:1fr,repeat([…]))#h(.25em)#context fol-at(it.element.location())])
    }))
    sec([目录],outline(title:none,depth:3,indent:1.4em))
  }
  if "abbreviations" in slots{sec([缩略语表],slots.abbreviations)}
  if "symbols" in slots{sec([主要符号表],slots.symbols)}
  new()
  let live-head=context{
    let pick=query(heading.where(level:1)).filter(x=>x.location().page()<=here().page()).at(-1,default:none)
    if pick != none{
      head(if pick.numbering==none{pick.body}else{
        [#numbering(pick.numbering,..counter(heading).at(pick.location())) #pick.body]
      });v(2pt);line(length:100%,stroke:.5pt)
    }
  }
  set page(header:live-head,footer:fol("1"))
  counter(page).update(1);[#metadata(none)<nku-computing-main>];counter(heading).update(0)
  set figure.caption(separator:h(.5em))
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:5.5pt,spacing:0pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>{
    show table:t=>{
      let h=t.children.at(0,default:none)
      if h!=none and h.func()==table.header and f.numbering!=none and not t.children.any(x=>x.func()==table.hline){
        let n=h.children.len()
        let more=context if here().page()>f.location().page(){
          let k=counter(figure.where(kind:table)).at(f.location()).first()
          block(inset:(bottom:5pt),width:100%,align(right,[续表 #numbering(f.numbering,k)]))
        }
        table(columns:t.columns,table.header(table.cell(colspan:n,inset:0pt,more),table.hline(stroke:1pt),
          ..h.children,table.hline(stroke:.5pt)),..t.children.slice(1),table.hline(stroke:1pt))
      }else{t}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:3pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5.5pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  show raw.where(block:true):it=>block(stroke:(top:.5pt,bottom:.5pt),fill:white,inset:(y:5pt),width:100%,{
    set text(font:mono-stack,size:10.5pt)
    set par(first-line-indent:0pt,leading:2pt)
    it
  })
  let phon=counter(footnote)
  let note-mark(n,p)=context {
    let on-page=query(footnote).filter(f=>f.location().page()==p)
    let base=if on-page.len()>0{phon.at(on-page.first().location()).at(0,default:n)}else{n}
    let i=calc.max(1,n - base + 1)
    if i <= 20{str.from-unicode(9311+i)}
    else if i <= 35{str.from-unicode(12860+i)}
    else if i <= 50{str.from-unicode(12941+i)}
    else{box(circle(stroke:.4pt,inset:1pt,text(size:.65em,str(i))))}
  }
  set footnote(numbering:n=>context note-mark(n,here().page()))
  set footnote.entry(indent:0pt)
  show footnote.entry:it=>context {
    let loc=it.note.location()
    block(breakable:false,[#link(loc,note-mark(phon.at(loc).first(),loc.page()))#h(1em)#it.note.body])
  }
  show footnote.entry:set text(font:face,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let envs=(theorem:"定理",lemma:"引理",proposition:"命题",corollary:"推论",definition:"定义",example:"例",remark:"注")
  show figure:f=>{
    if f.kind not in envs.keys(){f}
    else{
      let word=upper(f.kind.first())+f.kind.slice(1)
      show text.where(text:word):it=>text(envs.at(f.kind),font:zh-kai,weight:"bold")
      f
    }
  }
  let reset()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    for k in envs.keys(){counter(figure.where(kind:k)).update(0)}
  }
  let back(t,c)={new();heading(t,numbering:none);c}
  let run(items,app:false)={
    let k=0
    let i=items.position(chapter)
    let items=if app{
      if i==none{(heading([]),)+items}
      else if i>0{
        let pre=items.slice(0,i)

        (items.at(i),)+pre+items.slice(i+1)
      }else{items}
    }else{items}
    for x in items{
      if chapter(x){
        new();reset()
        let label=x.at("label",default:none)
        if app{
          k+=1
          let h=heading([附录 #numbering("A",k)　#x.body],numbering:none)
          if label==none{h}else{[#h#label]}
        }else if x.body in ([结论],[结论与展望],[总结与展望]){
          let h=heading(x.body,numbering:none)
          if label==none{h}else{[#h#label]}
        }else{k+=1;x}
      }else{
        let j=calc.max(1,k)
        let serial(n)=numbering(if app{"A.1"}else{"1.1"},j,n)
        set figure(numbering:serial)
        let l=x.at("label",default:none)
        let p=if l==none{(:)}else{g("equation_parts",d:(:)).at(str(l),default:(:))}
        set math.equation(numbering:n=>[(#if p.at("special",default:"")==""{
          [#serial(n)#p.at("suffix",default:"")]
        }else{[#numbering(if app{"A"}else{"1"},j).#p.special]})])
        if x.func()==math.equation and x.block and p.at("same_number",default:false){counter(math.equation).update(n=>calc.max(0,n - 1))}
        x
      }
    }
  }
  run(body)
  if "appendix" in slots{run(nodes(slots.appendix),app:true)}
  if slots.bibliography!=none and slots.bibliography!=[]{
    back([参考文献],{
      show regex("et al\\.?"):set text(style:"italic")
      render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:0pt,hanging-indent:2em)
    })
  }
  if not blind and "acknowledgements" in slots{back([致谢],slots.acknowledgements)}
  if not blind and g("archive_pdf")!=""{
    oni-embed-pdf-pages(g("archive_pdf"),pages:range(1,calc.max(1,calc.floor(g("archive_pages",d:1)))+1))
  }
}
