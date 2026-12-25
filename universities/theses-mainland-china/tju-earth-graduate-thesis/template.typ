#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let keep-label(source,h) = {
    let tag=if source==none{none}else{source.at("label",default:none)}
    if tag==none{h}else{[#h#tag]}
  }
  show:oni-academic-defaults
  let b=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let ns=if b{()}else{meta.authors.map(x=>x.name)}
  let level=if g("doctoral")==true{"博士"}else{"硕士"}
  let face=latin-serif+zh-serif
  let hei=latin-sans+zh-sans
  let geo=(paper:"a4",margin:(top:27.5mm,bottom:25.4mm,left:35.7mm,right:27.7mm))
  let new()=pagebreak(weak:true)
  let odd()={
    [#metadata(none)<tju-ge-before>]
    pagebreak(weak:true,to:"odd")
    [#metadata(none)<tju-ge-after>]
  }
  let parts(x)=if x.func()==[].func(){x.children}else{(x,)}
  let chapter(x)=x.func()==heading and x.depth==1
  let blank-page(p)=query(<tju-ge-before>).zip(query(<tju-ge-after>)).any(((a,b))=>
    (a.location().page() < p and p < b.location().page()) or
    (calc.even(p) and a.location().page()==p and b.location().page()==p+1
      and not ("abstract" in slots or "abstract-en" in slots) and not parts(slots.body).any(chapter)))
  let clean(x)=page(..geo,header:none,footer:none,numbering:none,x)
  let c(x,n:12pt,font:face,weight:"regular")=align(center,{
    set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
    text(x,size:n,font:font,weight:weight)
  })
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  if not b and g("cover_pdf")!=""{oni-embed-pdf-pages(g("cover_pdf"),pages:(1,))}
  clean({
    set par(first-line-indent:0pt,justify:false)
    v(70pt);c(meta.title,n:22pt,weight:"bold")
    if g("title_en")!=""{v(19pt);c(g("title_en"),n:19pt,font:latin-serif,weight:"bold")}
    v(55pt)
    let infostack=(([一级学科：],g("discipline")),([研究方向：],g("research")))
    let info=if b{infostack}else{infostack+(([作者姓名：],ns.join("、")),([指导教师：],g("supervisor")))}
    block(inset:(left:42pt,right:24pt),grid(columns:(6em,1fr),row-gutter:12pt,..info.flatten()))
    if not b{
      v(34pt)
      let committee=g("committee").split("\n").filter(x=>x!="")
      let rows=if committee.len()==0{([主席],[],[],[],[委员],[],[],[])}
        else{committee.enumerate().map(((i,r))=>{
          let k=r.split("|")
          (if i==0{[主席]}else{[委员]},k.at(0,default:""),k.at(1,default:""),k.at(2,default:""))
        }).flatten()}
      set table(align:center+horizon,inset:6pt,stroke:.55pt)
      table(columns:(76pt,1fr,1fr,1.7fr),
        [答辩日期],table.cell(colspan:3,g("defense_date")),
        [答辩委员会],[姓名],[职称],[工作单位],..rows)
    }
    v(30pt);c([天津大学地球系统科学学院],n:16pt)
    if not b and g("submit_date")!=""{v(10pt);c(g("submit_date"),n:14pt)}
  })
  if not b{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{clean({
      v(29pt);c([独创性声明],n:16pt,weight:"bold");v(20pt)
      [本人声明所呈交的学位论文是本人在导师指导下进行的研究工作和取得的研究成果，除了文中特别加以标注和致谢之处外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得天津大学或其他教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示了谢意。]
      v(48pt);align(left,[学位论文作者签名：　　　　　签字日期：　　　年　月　日])
      v(63pt);c([学位论文版权使用授权书],n:16pt,weight:"bold");v(20pt)
      [本学位论文作者完全了解天津大学有关保留、使用学位论文的规定。特授权天津大学可以将学位论文的全部或部分内容编入有关数据库进行检索，并采用影印、缩印或扫描等复制手段保存、汇编以供查阅和借阅。同意学校向国家有关部门或机构送交论文的复印件和磁盘。]
      parbreak();[（保密的学位论文在解密后适用本授权说明）]
      v(40pt);align(left,[学位论文作者签名：　　　　　　导师签名：])
      v(16pt);align(left,[签字日期：　　年　月　日　　　　　签字日期：　　年　月　日])
    })}
  }
  let fol(pat)=context if not blank-page(here().page()){c(counter(page).display(pat),n:9pt,font:latin-serif)}
  let body=parts(slots.body)
  set page(..geo,header:none,footer:fol("I"),footer-descent:7.9mm,numbering:"I")
  counter(page).update(1)
  let abs-doc(doc,en:false)={
    c(if en{[ABSTRACT]}else{[摘　要]},n:22pt,font:if en{latin-serif}else{face},weight:"bold")
    v(30pt);doc
    let ws=if en{meta.keywords_en_list}else{meta.keywords_list}
    if ws.len()>0{
      v(20pt);block({
        set par(first-line-indent:0pt,justify:false)
        [#text(if en{[KEY WORDS: ]}else{[关键词：]},size:14pt,weight:"bold")#(if en{ws.map(w=>{let chars=w.clusters();if chars.len()==0{w}else{upper(chars.at(0))+chars.slice(1).join("")}}).join(", ")}else{ws.join("，")})]
      })
    }
  }
  if "abstract" in slots{abs-doc(slots.abstract)}
  if "abstract-en" in slots{new();set text(font:latin-serif,lang:"en");abs-doc(slots.at("abstract-en"),en:true)}
  let hnum(..n)=if n.pos().len()==1{[第 #n.pos().at(0,default:0) 章]}else{numbering("1.1",..n.pos())}
  set heading(numbering:hnum)
  show heading:h=>{
    let l=calc.min(h.level,4)
    let sep=(32pt,20pt,13pt,10pt).at(l - 1)
    let sz=(15pt,14pt,14pt,12pt).at(l - 1)
    align(if l==1{center}else{left},block(above:sep,below:sep,sticky:true,{
      set text(font:hei,size:sz,weight:"bold")
      set par(first-line-indent:0pt,leading:20pt - sz,spacing:20pt - sz,justify:false)
      h
    }))
  }
  if body.any(chapter){
    new();heading([目　录],numbering:none,outlined:false)
    show outline.entry:set text(font:face,size:12pt)
    show outline.entry:set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    outline(title:none,depth:3,indent:2em)
  }
  odd()
  let running=context{
    let h=query(heading.where(level:1)).filter(x=>x.location().page()<=here().page()).last(default:none)
    let p=counter(page).get().at(0,default:1)
    let v=if calc.even(p){[天津大学#(level)学位论文]}
      else if h==none{[]}
      else if h.numbering==none{h.body}else{[#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]}
    if not blank-page(here().page()){c(v,n:10.5pt)}
  }
  set page(..geo,header:running,header-ascent:12.5mm,footer:fol("1"),footer-descent:7.9mm,numbering:"1")
  counter(page).update(1);counter(heading).update(0)
  set footnote(numbering:"1")
  show footnote.entry:set text(font:face,size:10.5pt)
  show footnote.entry:set par(leading:6.5pt,spacing:6.5pt,first-line-indent:0pt)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:6.5pt,spacing:6.5pt)
  show figure.caption:set align(center)
  show figure.where(kind:image):set figure(supplement:[图],gap:6pt)
  show figure.where(kind:table):set figure(supplement:[表],gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:20pt,below:20pt)
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:3pt))
  show figure.where(kind:table):fg=>{
    show table:it=>{
      let hdr=it.children.at(0,default:none)
      if hdr==none or hdr.func()!=table.header or it.children.any(x=>x.func()==table.hline){it}
      else{
        let cont=table.cell(colspan:hdr.children.len(),inset:0pt,context if here().page()>fg.location().page() and fg.numbering!=none{
          let sel=figure.where(kind:table)
          c([表 #numbering(fg.numbering,..counter(sel).at(fg.location()))（续）],n:10.5pt);v(5pt,weak:false)
        })
        table(columns:it.columns,align:it.align,inset:it.inset,
          table.header(cont,table.hline(stroke:1pt),..hdr.children,table.hline(stroke:.65pt)),
          ..it.children.slice(1),table.hline(stroke:1pt))
      }
    }
    fg
  }
  let render(xs,k,app:false)={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    counter(math.equation.where(block:true)).update(0);counter(footnote).update(0)
    let num(n)=numbering(if app{"A-1"}else{"1-1"},k,n)
    show figure.where(kind:image):set figure(numbering:num)
    show figure.where(kind:table):set figure(numbering:num)
    set math.equation(numbering:n=>[(#num(n))],number-align:right,supplement:[式])
    xs.join()
  }
  let starts(xs)=xs.enumerate().filter(((_,x))=>chapter(x)).map(((i,_))=>i)
  let st=starts(body)
  if st.len()==0{render(body,1)}
  else{
    if st.at(0,default:0)>0{render(body.slice(0,st.at(0,default:0)),1)}
    for (i,k) in st.enumerate(){
      if i>0 or st.at(0,default:0)>0{odd()}
      render(body.slice(k,st.at(i+1,default:body.len())),i+1)
    }
  }
  let sec(t,x)={new();heading(t,numbering:none);x}
  if slots.at("bibliography",default:none) not in (none,[],[ ]){
    sec([参考文献],render-bib(slots.bibliography,size:12pt,leading:5pt,entry-spacing:8pt))
  }
  if "appendix" in slots{
    let xs=parts(slots.appendix)
    let st=starts(xs)
    if st.len()==0{sec([附录 A],render(xs,1,app:true))}
    else{
      for (i,j) in st.enumerate(){
        let subsection(x)=if chapter(x){keep-label(x,heading([附录 #numbering("A",i+1)　#x.body],numbering:none))}
          else if x.func()==heading{keep-label(x,heading(x.body,level:x.depth,outlined:false,numbering:none))}else{x}
        let prefix=if i==0{xs.slice(0,j)}else{()}
        let anchor=if prefix.len()>0 and repr(prefix.last().func())=="context"{(prefix.pop(),)}else{()}
        let p=(anchor+(xs.at(j),)+prefix+xs.slice(j+1,st.at(i+1,default:xs.len()))).map(subsection)
        new();render(p,i+1,app:true)
      }
    }
  }
  let pub=slots.at(if b{"publications-blind"}else{"publications"},default:none)
  if pub!=none{sec([发表论文和参加科研情况说明],pub)}
  if not b and "acknowledgements" in slots{sec([致　谢],slots.acknowledgements)}
}
