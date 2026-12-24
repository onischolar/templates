#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k,d:"")=meta.at(k,default:d);let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let margin=(x:31.7mm,y:25.4mm)
  let new()=pagebreak(weak:true);let mid(c,n:12pt,font:zh-serif,weight:"regular",pitch:23.3pt)={
    set text(font:font,size:n,weight:weight,top-edge:n,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:calc.max(4pt,pitch - n),spacing:0pt,justify:false)
    align(center,c)
  }
  let leaf(c)=page(paper:"a4",margin:margin,header:none,footer:none,numbering:none,c)
  let head(c)=block(above:0pt,below:0pt,{
    mid(c,n:10.5pt,pitch:16pt)
    v(1pt)
    line(length:100%,stroke:.5pt)
  })
  let folio(p)=context mid(counter(page).display(p),n:10.5pt,font:latin-serif,pitch:16pt)
  let field(c)=block(width:100%,stroke:(bottom:.65pt),inset:(bottom:3pt),c)
  let dual=g("dual_degree",d:false);set document(title:meta.title,author:names)
  set text(font:zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:11.3pt,spacing:11.3pt,justify:true)
  if not blind{
    leaf({
      set par(first-line-indent:0pt,leading:6pt,spacing:0pt,justify:false)
      v(.53fr)
      mid([南 开 大 学],n:if dual{48pt}else{56pt},font:zh-serif,weight:"bold",pitch:62pt)
      v(12pt)
      mid([本科生毕业论文（设计）],n:if dual{18pt}else{22pt},pitch:29pt)
      if dual{v(5pt);mid([（双学位专用）],n:18pt)}
      v(.55fr)
      set text(font:zh-serif,size:16pt,top-edge:16pt,bottom-edge:0pt)
      let ttl=(([中文题目：],meta.title),([外文题目：],g("title_en"))).filter(x=>x.last()!="")
      grid(columns:(90pt,1fr),column-gutter:5pt,row-gutter:14pt,align:left+top,
        ..ttl.map(((k,v))=>(k,field([#v]))).flatten())
      v(.57fr)
      let items=((([学　　号：],g("student_id")),([姓　　名：],names.join("、")),([年　　级：],g("cohort")),
        ([专　　业：],g("major")),([系　　别：],g("department")),([学　　院：],[生命科学学院])) +
        (if dual{(([双修专业：],g("dual_major")),([双修院系：],g("dual_school")))}else{()}) +
        (([指导教师：],g("advisor")),([完成日期：],g("completed"))))
      set text(size:15pt,top-edge:15pt)
      align(center,block(width:116mm,grid(columns:(96pt,1fr),column-gutter:6pt,row-gutter:9pt,
        align:left+horizon,..items.filter(x=>x.last()!="").map(((k,v))=>(k,field([#v]))).flatten())))
      v(.62fr)
    })
    if g("statement_pdf")!=""{
      oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))
    }else{
      leaf({
        v(34pt)
        set par(leading:10pt,spacing:10pt)
        mid([关于南开大学本科生毕业论文（设计）的声明],n:16pt,font:zh-sans,weight:"bold")
        v(24pt)
        [本人郑重声明：所呈交的学位论文，是本人在指导教师指导下进行研究工作所取得的成果。除文中已经注明引用的内容外，本学位论文的研究成果不包含任何他人创作的、已公开发表或没有公开发表的作品内容。对本论文所涉及的研究工作做出贡献的其他个人和集体，均已在文中以明确方式标明。本学位论文原创性声明的法律责任由本人承担。]
        v(24pt)
        align(right,block([学位论文作者签名：　　　　　　　　　#linebreak()年　　月　　日]))
        v(18pt)
        [本人声明：该学位论文是本人指导学生完成的研究成果，已经审阅过论文的全部内容，并能够保证题目、关键词、摘要部分中英文内容的一致性和准确性。]
        v(24pt)
        align(right,block([学位论文指导教师签名：　　　　　　　　#linebreak()年　　月　　日]))
      })
    }
  }
  let front(c)=[#metadata(c) <nku-front-mark>]
  let front-head=context{
    let page-now=here().page()
    let marks=query(<nku-front-mark>).filter(x=>x.location().page() <= page-now)
    if marks.len()>0{head(marks.last().value)}
  }
  set page(paper:"a4",margin:margin,header:front-head,header-ascent:8.5pt,
    footer:folio("I"),footer-descent:10pt,numbering:"I")
  counter(page).update(1)
  let tags(label,items,en:false)=if items.len()>0{
    v(35.3pt)
    block({
      set par(first-line-indent:0pt,justify:false)
      text(label,font:if en{latin-serif}else{zh-sans},weight:"bold")
      items.join(if en{"; "}else{"；"})
    })
  }
  if "abstract" in slots{
    front([摘要])
    mid([摘　　要],n:14pt,font:zh-sans,weight:"bold",pitch:28pt)
    v(14pt)
    slots.abstract
    tags([关键词：],meta.keywords_list)
  }
  if "abstract-en" in slots{
    new();front([Abstract])
    mid([Abstract],n:14pt,font:latin-serif,weight:"bold")
    v(14pt)
    set text(font:latin-serif,lang:"en")
    slots.at("abstract-en")
    tags([Keywords: ],meta.keywords_en_list,en:true)
  }
  let pieces(c)=if c.func()==[].func(){c.children}else{(c,)}
  let root(x)=x.func()==heading and x.at("depth",default:1)==1 and x.at("outlined",default:true)
  let doc=pieces(slots.body)
  let num(..vals)={
    let s=vals.pos()
    let patterns=("一、","（一）","1.","(1)","①")
    numbering(patterns.at(calc.min(5,s.len()) - 1),s.last())
  }
  set heading(numbering:num)
  show heading:set text(font:zh-sans,size:12pt,top-edge:12pt,bottom-edge:0pt)
  show heading:set par(first-line-indent:0pt,leading:8pt,spacing:0pt,justify:false)
  show heading:set block(sticky:true,above:11.3pt,below:11.3pt)
  show heading.where(level:1):set text(size:15pt,top-edge:15pt)
  show heading.where(level:2):set text(size:14pt,top-edge:14pt)
  if "abstract" in slots or doc.any(root){
    new();front([目录])
    mid([目　　录],n:16pt,font:zh-sans,weight:"bold")
    v(12pt)
    show outline.entry:it=>link(it.element.location(),block(below:8.3pt,{
      set text(font:zh-serif,size:if it.level==1{15pt}else{14pt})
      set par(first-line-indent:0pt,leading:8.3pt,spacing:0pt,justify:false)
      it.indented(it.prefix(),[#it.body()#h(.25em)#box(width:1fr,it.fill)#h(.25em)#it.page()])
    }))
    outline(title:none,depth:2,indent:1.5em)
    new()
  }
  let live-head=context{
    let p=here().page()
    let all=query(heading.where(level:1))
    let same=all.filter(x=>x.location().page()==p)
    let past=all.filter(x=>x.location().page() < p).at(-1,default:none)
    let first=same.at(0,default:none)
    let title=if first!=none and (past==none or first.location().position().y < 25.4mm + 25pt){first}else{past}
    if title==none{head([正文])}else{head(title.body)}
  }
  set page(header:live-head,footer:folio("1"),numbering:"1")
  counter(page).update(1)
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
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show ref:it=>{
    let t=it.element
    if t!=none and t.func()==heading and t.numbering==none{link(t.location(),t.body)}else{it}
  }
  show super:it=>{
    let b=it.body
    let raw=b.at("children",default:(b,)).map(x=>x.at("text",default:"")).join()
    let m=raw.match(regex("^\\[([0-9]+):([0-9]+(?:[-–][0-9]+)?)\\]$"))
    if m==none{it}else{super("["+m.captures.first()+"]"+m.captures.last())}
  }
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure.caption(position:top)
  show align:a=>{
    let note=a.body.fields().at("child",default:none);if a.alignment!=left or note==none{a}else{align(center,text(size:10.5pt,note))}
  }
  show figure.where(kind:image):f=>{
    let cluster=pieces(f.body).first()
    let panels=if cluster.func()==grid{cluster.children.map(cell=>{
      let panel=cell.at("body",default:[])
      if panel.func()==figure and panel.kind=="oni-subfigure"{panel.body}else{panel}
    })}else{()}
    let group=panels.len()>0 and panels.all(p=>{
      let nodes=pieces(p.at("body",default:[]))
      (p.func()==align and nodes.len()>1 and nodes.at(1).func()==block and
        pieces(nodes.at(1).body).first().at("text",default:"").match(regex("^\\([a-z]+\\)$"))!=none)
    })
    if not group{f}else{
      let desc(i)={
        let nodes=pieces(panels.at(i).body).slice(1)
        let marker=numbering("a",i+1)
        let title=pieces(nodes.first().body).slice(2).sum(default:[])
        let small=text(size:.85em,[]).func()
        let trans=nodes.slice(1).filter(x=>x.body.func()!=small).map(x=>x.body).sum(default:[])
        let notes=nodes.slice(1).filter(x=>x.body.func()==small).map(x=>x.body.at("child",default:x.body)).sum(default:[])
        (marker:marker,title:[#title#if trans!=[]{[　#trans]}],notes:notes)
      }
      let list=range(panels.len()).map(desc)
      show align:a=>{
        let k=panels.position(p=>p.body==a.at("body",default:[]))
        if k==none{a}else{align(center,[#pieces(a.body).first()#block(above:.35em)[#list.at(k).marker]])}
      }
      let annotation=block(above:3.5pt,below:0pt,align(center,{
        set text(font:zh-serif,size:10.5pt)
        set par(first-line-indent:0pt,leading:5.5pt,spacing:0pt)
        for d in list.filter(x=>x.title!=[]){[ #d.marker　#d.title　]}
        let notes=list.filter(x=>x.notes!=[])
        if notes.len()>0{linebreak();for d in notes{[ #d.marker　#d.notes　]}}
      }))
      show figure.caption.where(position:bottom):cap=>{
        let tail=pieces(cap.body).last()
        show text: t=>if tail.func()==text and t.text==tail.text{[#t#annotation]}else{t}
        if tail.func()==text{cap}else{[#cap#annotation]}
      }
      f
    }
  }
  set figure.caption(separator:h(2em))
  show figure.caption.where(position:top):set block(above:5.25pt,below:5.25pt,sticky:true)
  show figure.caption:set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:5.5pt,spacing:0pt)
  show table:set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:5.5pt,spacing:0pt)
  show table:set block(below:5.25pt)
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:3pt))
  show figure.where(kind:table):f=>{
    show table:t=>{
      let h=t.children.at(0,default:none)
      if h!=none and h.func()==table.header and f.numbering!=none and not t.children.any(x=>x.func()==table.hline){
        let cap=if f.caption==none{""}else{f.caption.body.at("text",default:"")}
        let split=g("table_parts",d:(:)).at(cap,default:(:))
        let more=context if here().page()>f.location().page(){block(width:100%,inset:(bottom:5pt),{
          let k=counter(figure.where(kind:table)).at(f.location()).at(0,default:1)
          align(right,[续表 #numbering(f.numbering,k)])
        })}else if split.at("incoming",default:"")!=""{block(width:100%,inset:(bottom:5pt),align(right,[#split.incoming]))}
        let exit=if split.at("outgoing",default:"")!=""{
          (table.footer(repeat:false,table.cell(colspan:t.columns.len(),stroke:none,align(right,[#split.outgoing]))),)
        }else{()}
        table(columns:t.columns,align:t.align,table.header(table.cell(colspan:t.columns.len(),stroke:none,inset:0pt,more),table.hline(stroke:1.5pt),
          ..h.children,table.hline(stroke:.75pt)),..t.children.slice(1),table.hline(stroke:1.5pt),..exit)
      }else{t}
    }
    f
  }
  let digits(k,n,pat)=if g("chapter_serial",d:false){numbering(pat,calc.max(1,k),n)}else{numbering("1",n)}
  let set-serial(x,k,pat:"1.1")={
    let tag=x.at("label",default:none)
    let part=if x.func()==math.equation and x.block and tag!=none{
      g("equation_parts",d:(:)).at(str(tag),default:(:))
    }else{(:)}
    let serial=part.at("suffix",default:"")
    if part.at("same_number",default:false){counter(math.equation).update(n=>calc.max(0,n - 1))}
    set figure(numbering:n=>digits(k,n,pat))
    set math.equation(numbering:n=>[（#digits(k,n,pat)#serial）],supplement:[式])
    x
  }
  let reset()=if g("chapter_serial",d:false){
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let k=0
  for x in doc{
    if root(x){k+=1;reset();x}else{set-serial(x,k)}
  }
  let end-sec(h,c,n:14pt,alignment:center)={
    new()
    show heading.where(level:1):set align(alignment)
    show heading.where(level:1):set text(size:n,top-edge:n)
    heading(h,numbering:none)
    c
  }
  if "appendix" in slots{
    end-sec([附　　录],{
      set heading(numbering:none)
      let a=0
      let nodes=pieces(slots.appendix)
      if nodes.at(0,default:[])==[] or not root(nodes.first()){reset()}
      for x in nodes{
        if root(x){
          a+=1
          reset()
          let h=heading(level:2,x.body,numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
        }else{set-serial(x,calc.max(1,a),pat:"A.1")}
      }
    })
  }
  if slots.bibliography!=none and slots.bibliography!=[]{
    end-sec([参考文献],{
      show regex("et al\\.?"):set text(style:"italic")
      show regex("\\[J(?:/OL)?\\][.．] ?[^,，]+[,，] ?[12][0-9]{3}"):v=>{
        let x=v.text.match(regex("^(\\[J(?:/OL)?\\][.．] ?)([^,，]+)([,，] ?)([12][0-9]{3})$")).captures
        [#x.at(0)#if x.at(1).contains(regex("\\p{Han}")){x.at(1)}else{emph(x.at(1))}#x.at(2)#strong(x.at(3))]
      }
      show grid.cell.where(x:0):it=>pad(right:1.5em,it)
      render-bib(slots.bibliography,size:10.5pt,leading:7.5pt,entry-spacing:7.5pt,hanging-indent:2em)
    },alignment:left)
  }
  if not blind and "acknowledgements" in slots{
    let c=slots.acknowledgements
    context if measure(c,width:146.6mm).height <= 685pt{end-sec([致　　谢],c)}
  }
  if not blind and g("archive_pdf")!=""{
    oni-embed-pdf-pages(g("archive_pdf"),pages:range(1,calc.max(1,calc.floor(g("archive_pages",d:1)))+1))
  }
}
