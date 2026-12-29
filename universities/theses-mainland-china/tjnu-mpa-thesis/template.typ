#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let g(k)=meta.at(k,default:"")
  let base=(paper:"a4",margin:(top:30mm,bottom:30mm,x:25mm))
  let serif=(..latin-serif,..zh-serif)
  let sans=(..latin-sans,..zh-sans)
  let line(c,size:16pt,font:sans,bold:true)=align(center,text(c,size:size,font:font,weight:if bold{"bold"}else{"regular"}))
  let leaf(c)=page(..base,header:none,footer:none,numbering:none,c)
  let sec(c,out:true)=heading(c,numbering:none,outlined:out)
  let br()=pagebreak(weak:true)
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let bs=nodes(slots.body)
  let has-head=bs.any(c=>c.func()==heading)
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,first-line-indent:(amount:2em,all:true),justify:true)
  if not blind{
    if g("cover_pdf")!=""{oni-embed-pdf-pages(g("cover_pdf"),pages:(1,))}else{leaf({
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
      let fill(v,w)=block(width:w,below:1pt,stroke:(bottom:.4pt),text(v,size:10.5pt))
      grid(columns:(auto,28mm,12mm,auto,30mm),row-gutter:8pt,align:left+bottom,
        [分类编号：],fill(g("classification"),25mm),[],[单位代码：],fill("10065",28mm),
        [密　　级：],fill(g("security"),25mm),[],[学　　号：],fill(g("student_id"),28mm))
      v(23mm);align(center,image("university.png",alt:"天津师范大学校名",width:91mm));v(12mm)
      line([公共管理硕士（MPA）],size:29pt,font:serif,bold:false)
      v(10mm);line([专业学位论文],size:28pt,bold:false);v(19mm)
      grid(columns:(auto,1fr),column-gutter:4pt,align:left+top,text([论文题目：],size:17pt),text(meta.title,size:17pt,weight:"bold"))
      v(1fr)
      align(center,grid(columns:(31mm,69mm),row-gutter:5pt,
        [学生姓名：],names.join("、"),[学　　号：],g("student_id"),[研究方向：],g("research_area"),
        [指导教师：],g("advisor"),[实践导师：],g("practice_advisor")))
      v(11mm);line(if g("date")==""{[年　　月]}else{g("date")},size:12pt,font:serif,bold:false)
    })}
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:if g("statement_two_pages")==true{(1,2)}else{(1,)})}else{leaf({
      let sig(k)=[#k #h(26mm) 日期：　　年　月　日]
      line([原创性声明]);v(12pt)
      [本人声明所呈交的论文是我个人在导师指导下进行的研究工作及取得的研究成果。尽我所知，除了文中特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得天津师范大学或其它教育机构的学位或证书而使用过的材料。与我一同工作的同志对本研究所做的任何贡献均已在论文中作了明确的说明并表示了谢意。]
      v(12mm);align(right,sig([论文作者签名：]));v(17mm)
      line([研究生学位论文使用授权说明]);v(6pt)
      line([（必须装订在提交学校图书馆的印刷本）],size:12pt,font:serif,bold:false);v(12pt)
      [本人完全了解天津师范大学关于收集、保存、使用研究生学位论文的规定，即：]
      list([按照学校要求向图书馆提交学位论文的印刷本和电子版本；],
        [图书馆有权保存学位论文的印刷本和电子版，并通过校园网向本校读者提供全文与阅览服务。],
        [图书馆可以采用数字化或其它手段保存论文；],
        [因某种特殊原因需要延迟发布学位论文，按学位论文保密规定处理，保密论文在解密后遵守此规定。])
      v(13mm);align(right,[论文作者签名： #h(22mm) 导师签名： #h(20mm)])
      v(6mm);align(right,[日期：　　年　月　日])
    })}
  }
  let running(c)=line(c,size:10.5pt,font:serif,bold:false)
  let front-head=if blind{none}else{running([天津师范大学公共管理硕士（MPA）研究生学位论文])}
  set page(..base,header:front-head,header-ascent:10mm,footer:none,numbering:none)
  if "abstract" in slots{
    line([中文摘要]);v(14pt);slots.abstract
    if meta.keywords_list.len()>0{v(14pt);block({set par(first-line-indent:0pt);[#strong([关键词])：#meta.keywords_list.join("；")]})}
  }
  if "abstract-en" in slots{
    br();line([Abstract],font:latin-serif);v(14pt)
    {set text(font:latin-serif,lang:"en");slots.at("abstract-en")
     if meta.keywords_en_list.len()>0{v(14pt);block({set par(first-line-indent:0pt);[#strong([Key words]): #meta.keywords_en_list.join(", ")]})}}
  }
  let hno(..a)={
    let x=a.pos().last()
    if a.pos().len()==1{numbering("一、",x)}else if a.pos().len()==2{[（#numbering("一",x)）]}
    else if a.pos().len()==3{numbering("1.",x)}else{[（#x）]}
  }
  set heading(numbering:hno)
  show heading:hd=>{
    let d=hd.level
    let n=(15pt,14pt,12pt,12pt).at(d - 1,default:12pt)
    let c=if hd.numbering==none{hd.body}else{context [#counter(heading).display(hd.numbering)#h(.18em)#hd.body]}
    block(width:100%,sticky:true,above:9pt,below:6pt,{set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false);text(c,size:n,font:sans,weight:"bold")})
  }
  if has-head{
    br();line([目录]);v(14pt)
    {show outline.entry:set text(size:12pt,font:sans)
     set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
     outline(title:none,depth:2,indent:1em)}
  }
  br()
  let enc(n)=if n <= 20{str.from-unicode(9311+n)}else{str(n)}
  let reset=counter(footnote).update(0)
  set page(..base,header:context {
    reset
    let tops=query(heading.where(level:1))
    let on=tops.find(x=>x.location().page()==here().page())
    let last=tops.filter(x=>x.location().page() < here().page()).last(default:none)
    let title-head=if on!=none{on}else{last}
    if title-head!=none{
      let n=if title-head.numbering==none{[]}else{[#numbering(title-head.numbering,..counter(heading).at(title-head.location()))#h(.18em)]}
      running([#n#title-head.body])
    }
  },header-ascent:10mm,footer:context align(center,counter(page).display("1")),footer-descent:10mm,numbering:none)
  counter(page).update(1)
  set footnote(numbering:enc)
  set footnote.entry(indent:0pt)
  show footnote.entry:it=>context {
    let loc=it.note.location()
    block(breakable:false,{
      set text(font:serif,size:9pt,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
      [#link(loc,enc(counter(footnote).at(loc).first()))#h(.35em)#it.note.body]
    })
  }
  set table(align:center+horizon,inset:(x:4pt,y:3pt))
  show table:set text(font:serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption:set text(font:serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1.1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1.1")
  show figure.where(kind:table):set figure.caption(position:top)
  let major(x)=x.func()==heading and x.depth==1
  let marks=bs.enumerate().filter(((_,x))=>major(x)).map(((i,_))=>i)
  let render(xs,n)={
    for kind in (image,table){counter(figure.where(kind:kind)).update(0)}
    let num(i)=str(n)+"."+str(i)
    show figure.where(kind:image):set figure(numbering:num)
    show figure.where(kind:table):set figure(numbering:num)
    for x in xs{x}
  }
  if marks.len()==0{render(bs,1)}
  else{
    for x in bs.slice(0,marks.first()){x}
    let j=0
    for (i,k) in marks.enumerate(){
      let h=bs.at(k)
      let unnumbered=(if h.body.func()==text{h.body.text}else{""}) in ("导论","结论","绪论")
      if unnumbered{sec(h.body)}else{j+=1}
      render(bs.slice(if unnumbered{k+1}else{k},marks.at(i+1,default:bs.len())),calc.max(j,1))
    }
  }
  if slots.bibliography not in (none,[]) {
    br();sec([参考文献])
    block({
      set text(font:serif,size:9pt,top-edge:1em,bottom-edge:0pt)
      set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
      render-bib(slots.at("bib_manual",default:none),size:9pt,leading:3pt,entry-spacing:3pt)
      let rows=slots.bib_entries.enumerate().map(((i,e))=>e+(label:[#(i+1).],))
      if rows.len()>0{oni-bib-default(mode:"grid",entries:rows,leading:3pt,entry-spacing:3pt)}
    })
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
  if "appendix" in slots{pagebreak(weak:true);render-appendix(slots.appendix, bare:{br();sec([附录])})}
  if not blind and "acknowledgements" in slots{br();sec([致谢]);slots.acknowledgements}
}
