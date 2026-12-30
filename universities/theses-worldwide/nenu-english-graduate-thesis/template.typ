#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let keep-label(source,h) = {
    let tag=if source==none{none}else{source.at("label",default:none)}
    if tag==none{h}else{[#h#tag]}
  }
  let lang="english"
  let en=lang=="english"
  let hum=lang=="humanities"
  let b=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let private(k)=if b{""}else{g(k)}
  let phd=g("doctor")==true
  let pro=g("professional")==true
  let kind=if phd{"博士"}else{"硕士"}
  let f=(..latin-serif,..zh-serif)
  let he=zh-strong
  let names=if b{()}else{meta.authors.map(a=>a.name)}
  let page-base=(paper:"a4",margin:(x:25mm,y:20mm))
  let next()=pagebreak(weak:true)
  let choose(c,e)=if en{e}else{c}
  let t(c,n:12pt,font:f,weight:"regular")=text(c,size:n,font:font,weight:weight)
  let centered(c,n:16pt,font:he,weight:"bold")=block(width:100%,align(center,t(c,n:n,font:font,weight:weight)))
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:f,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:11.4pt,spacing:11.4pt)
  let leaf(c)=page(..page-base,numbering:none,header:none,footer:none,c)
  let horizontal-rule=line
  let line(c)=block(width:100%,inset:(bottom:2pt),stroke:(bottom:.5pt),align(center,c))
  let front(en-page,art:false)=leaf({
    set par(first-line-indent:0pt,leading:8pt,spacing:0pt,justify:false)
    let title=if en-page{if en{meta.title}else{g("title_en")}}else{if en{g("title_zh")}else{meta.title}}
    v(12pt)
    centered(if en-page{if phd{[A Dissertation]}else{[A Thesis]}}else{[#kind#[]研究生学位论文]},n:14pt,font:f,weight:"regular")
    v(5pt)
    align(center,t(if en-page{[School code: 10200　 Student ID: #private("student_id")　 Security level: #g("security_en")]}
      else{[学校代码：10200　 研究生学号：#private("student_id")　 密级：#g("security")]},n:10.5pt))
    v(5pt);line([])
    v(46pt)
    align(center,image(if phd{"nenu-logo-red.svg"}else{"nenu-logo-green.svg"},width:35mm,alt:"Northeast Normal University"))
    v(22pt)
    centered(title,n:16pt)
    if art and not en-page and g("title_en")!=""{v(10pt);centered(g("title_en"),n:16pt,font:latin-serif)}
    v(1fr)
    let author=if en-page and private("author_en")!=""{private("author_en")}else{names.join("、")}
    let row=if en-page{
      (([Author],author),([Supervisor],private("supervisor_en")),(if pro{[Degree Type]}else{[Primary Subject Classification]},g("subject_en")),(if pro{[Degree Field]}else{[Secondary Subject Classification]},g("major_en")),([Research Area],g("research_en")))
    }else{
      (([作　　者],author),([指导教师],private("supervisor")),(if pro{[学位类别]}else{[一级学科]},g("subject")),(if pro{[学位领域]}else{[二级学科]},g("major")),([研究方向],g("research")))
    }
    align(center,block(width:if en-page{144mm}else{95mm},grid(columns:(if en-page{62mm}else{24mm},1fr),
      row-gutter:10pt,column-gutter:4pt,align:left+horizon,..row.map(((label,val))=>(label,line(val))).flatten())))
    v(33pt)
    centered(if en-page{[Northeast Normal University Academic Degree Evaluation Committee]}else{[东北师范大学学位评定委员会]},n:11pt,font:f,weight:"regular")
    v(7pt)
    centered(if en-page{private("date_en")}else{private("date")},n:14pt,font:f,weight:"regular")
    v(32pt)
    if art{centered([勤 奋 创 新　为 人 师 表],n:14pt,font:he)}
  })
  if private("cover_pdf")!=""{oni-embed-pdf-pages(private("cover_pdf"),pages:(1,))}else{front(en,art:true)}
  front(en)
  if not en and g("title_en")!=""{front(true)}
  if en and g("title_zh")!=""{front(false)}
  if not b{
    if private("committee_pdf")!=""{oni-embed-pdf-pages(private("committee_pdf"),pages:(1,))}
    else if "committee" in slots{leaf({centered([学位论文评阅专家及答辩委员会人员信息]);v(24pt);align(center,slots.committee)})}
    if private("declaration_pdf")!=""{oni-embed-pdf-pages(private("declaration_pdf"),pages:(1,))}
    else{leaf({
      v(32pt);centered([独　创　性　声　明]);v(20pt)
      [本人郑重声明：所提交的学位论文是本人在导师指导下独立进行研究工作所取得的成果。据我所知，除了特别加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果。对本人的研究做出重要贡献的个人和集体，均已在文中作了明确的说明。本声明的法律结果由本人承担。]
      v(20pt);align(center,[论文作者签名：　　　　　　　日　　　　期：　　　　　　　])
      v(63pt);centered([学位论文使用授权书]);v(20pt)
      [本学位论文作者完全了解东北师范大学有关保留、使用学位论文的规定，即：东北师范大学有权保留并向国家有关部门或机构送交学位论文的复印件和电子版，允许论文被查阅和借阅。本人授权东北师范大学可以将学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或其它复制手段保存、汇编本学位论文。]
      [（保密的学位论文在解密后适用本授权书）]
      v(20pt)
      align(center,grid(columns:(1fr,1fr),row-gutter:16pt,[论文作者签名：　　　],[指导教师签名：　　　],[日　　　　期：　　　],[日　　　　期：　　　]))
    })}
  }
  let foil(k)=context align(center,t(counter(page).display(k),n:10.5pt,font:latin-serif))
  let page-head=if en{t([NENU PhD & Masters Dissertation],font:latin-serif)}else{t([东北师范大学#kind#[]学位论文],font:he)}
  let fmt(..tokens)={
    let ns=tokens.pos()
    let n=ns.last()
    if en and ns.len()==1{[Chapter #n]}
    else if not hum{numbering("1.1",..ns)}
    else if ns.len()==1{[第#numbering("一",n)章]}
    else if ns.len()==2{[#numbering("一",n)、]}
    else if ns.len()==3{[（#numbering("一",n)）]}
    else{[#n.]}
  }
  set heading(numbering:fmt)
  show heading:hd=>context {
    let d=hd.level
    let fs=if d==1{16pt}else if d==2{14pt}else{12pt}
    let title=if hd.numbering==none{hd.body}else{[#numbering(hd.numbering,..counter(heading).at(hd.location()))#h(.8em)#hd.body]}
    let family=if d<=2{he}else{f}
    set par(first-line-indent:0pt,justify:false,leading:fs*.95,spacing:fs*.95)
    if d==1 {v(48pt);centered(title,n:fs,font:family);v(24pt)}
    else{block(width:100%,sticky:true,above:if d<=3{6pt}else{0pt},below:0pt,t(title,n:fs,font:family,weight:if d==3{"bold"}else{"regular"}))}
  }
  let h1(c,listed:true)=heading(c,numbering:none,outlined:listed)
  let kids(doc)=if doc.func()==[].func(){doc.children}else{(doc,)}
  let section(c,doc)={next();h1(c);doc}
  set page(..page-base,numbering:"I",header:none,footer:foil("I"),footer-descent:10pt)
  counter(page).update(1)
  let abs-show(english,doc,kws)={
    h1(if english{[Abstract]}else{[摘　　要]})
    show figure.where(kind: image): set figure(alt:if english {"Figure omitted from the abstract."} else {"摘要中的图未排入。"})
      show figure.where(kind: table): set figure(alt:if english {"Table omitted from the abstract."} else {"摘要中的表未排入。"})
      show figure.where(kind: image): _ => block(width:100%,above:4pt,below:4pt,if english {[Figure omitted from the abstract in this format. Move it to the main text.]} else {[此版式摘要不排图，请移至正文。]})
      show figure.where(kind: table): _ => block(width:100%,above:4pt,below:4pt,if english {[Table omitted from the abstract in this format. Move it to the main text.]} else {[此版式摘要不排表，请移至正文。]})
      show image: _ => block(width:100%,above:4pt,below:4pt,if english {[Figure omitted from the abstract in this format. Move it to the main text.]} else {[此版式摘要不排图，请移至正文。]});
      let omitted-raw-table=label("oni-abstract-raw-table-"+if english {"en"} else {"zh"})
      show table: _ => [#metadata(none)#omitted-raw-table]
    doc
    context if query(omitted-raw-table).len()>0 {
      block(width:100%,above:4pt,below:4pt,if english {[Uncaptioned table omitted from the abstract in this format. Move it to the main text.]} else {[此版式摘要不排无题表，请移至正文。]})
    }
    if kws.len()>0{
      v(23.4pt);block({
        if english{set par(first-line-indent:0pt,hanging-indent:5.95 * .5em);[#strong[Key words:] #kws.join("; ")]}
        else{[#strong[关键词：]#kws.join("；")]}
      })
    }
    next()
  }
  if en{
    if "abstract" in slots{abs-show(true,slots.abstract,meta.keywords_list)}
    if "abstract-zh" in slots{abs-show(false,slots.at("abstract-zh"),meta.keywords_en_list)}
  }else{
    if "abstract" in slots{abs-show(false,slots.abstract,meta.keywords_list)}
    if "abstract-en" in slots{abs-show(true,slots.at("abstract-en"),meta.keywords_en_list)}
  }
  let body=kids(slots.body)
  let chapter(c)=c.func()==heading and c.depth==1
  if body.any(chapter){
    h1(choose([目　　录],[Table of Contents]))
    show outline.entry:it=>{
      set text(font:if it.level==1{he}else{f},size:12pt)
      set par(first-line-indent:0pt,justify:false,leading:11.4pt,spacing:11.4pt)
      link(it.element.location(),it.indented(it.prefix(),[#it.body()#h(.2em)#box(width:1fr,it.fill)#h(.2em)#it.page()]))
    }
    outline(title:none,depth:3,indent:1em)
  }
  if g("list_figures")==true{section(choose([插图目录],[List of Figures]),outline(title:none,target:figure.where(kind:image)))}
  if g("list_tables")==true{section(choose([附表目录],[List of Tables]),outline(title:none,target:figure.where(kind:table)))}
  if "symbols" in slots{section(choose([符号和缩略语说明],[List of Symbols and Acronyms]),{set par(first-line-indent:0pt);slots.symbols})}
  next()
  set page(..page-base,numbering:"1",header:context {counter(footnote).update(0);align(center,page-head)},header-ascent:12pt,footer:foil("1"),footer-descent:10pt)
  counter(page).update(1)
  set footnote(numbering:"①")
  show footnote.entry:set text(font:f,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  show figure.caption:set text(font:f,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:9.9pt,spacing:9.9pt,justify:false)
  show figure.caption:set align(center)
  set figure.caption(separator:h(.5em))
  show figure.where(kind:image):set figure(supplement:choose([图],[Figure]))
  show figure.where(kind:table):set figure(supplement:choose([表],[Table]))
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:none,align:center+horizon,inset:(x:3pt,y:3pt))
  show table:set text(font:f,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:3.2pt,spacing:3.2pt,justify:false)
  show figure.where(kind:table): fg=>context{
    let t=fg.body.fields().at("children",default:(fg.body,)).first()
    let hd=t.fields().at("children",default:()).first(default:none)
    if hd==none or hd.func()!=table.header or t.children.any(x=>x.func()==table.hline){fg}else{
      let cols=t.columns.len()
      let width=160mm
      let rows=1+calc.ceil((t.children.len()-1)/cols)
      set table(stroke:(_,y)=>(bottom:if y==0{1pt}else if y==rows - 1{1.5pt}else{none}))
      let idx=query(figure.where(kind:table)).position(g=>g.location()==fg.location())
    let mark=label("oni-table-first-"+str(if idx==none{0}else{idx}))
      show figure.caption: cap=>[#metadata(none)#mark#cap]
      show table.cell: cell=>context{
        let header-row=cell.y==0
        let loc=query(mark).at(0,default:none)
        let first-page=if loc==none{fg.location().page()}else{loc.location().page()}
        let continued=header-row and here().page()>first-page and fg.caption!=none and fg.numbering!=none
        let caption=if continued{
          let n=numbering(fg.numbering,..counter(figure.where(kind:table)).at(fg.location()))
          block(width:width,above:0pt,below:0pt,centered([#choose([续表],[Table]) #n #h(.5em)#fg.caption.body#if en{[ (continued)]}],n:10.5pt,font:f,weight:"regular"))
        }else{[]}
        let gap=if continued{measure(caption,width:width).height+8pt}else{0pt}
        block(width:width/cols,above:0pt,below:0pt,{
          if header-row and cell.x==0{
            if continued{place(top+left,pdf.artifact(caption))}
            place(top+left,dy:gap - 3pt,horizontal-rule(length:width,stroke:1.5pt))
          }
          if continued{v(gap,weak:false)}
          cell
        })
      }
      fg
    }
  }
  let numbered(items,prefix)={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation.where(block:true)).update(0)
    let n(i)=prefix+"."+str(i)
    show figure.where(kind:image):set figure(numbering:n)
    show figure.where(kind:table):set figure(numbering:n)
    set math.equation(numbering:i=>[(#n(i))],number-align:right)
    for it in items{it}
  }
  let ix(seq)=seq.enumerate().filter(((_,x))=>chapter(x)).map(((i,_))=>i)
  let idx=ix(body)
  if idx.len()==0{numbered(body,"1")}
  else{
    for x in body.slice(0,idx.first()){x}
    for (i,j) in idx.enumerate(){
      if i>0{next()}
      numbered(body.slice(j,idx.at(i+1,default:body.len())),str(i+1))
    }
  }
  if slots.at("bibliography",default:none) not in (none,[]){
    section(choose([参考文献],[References]),render-bib(slots.bibliography,size:12pt,leading:3.6pt,entry-spacing:3.6pt,hanging-indent:6mm))
  }
  if "appendix" in slots{
    let seq=kids(slots.appendix)
    let jj=ix(seq)
    let title(a,c)=[#choose([附录],[Appendix ])#a#h(.8em)#text(size:0pt)[ ]#c]
    if jj.len()==0{section(title("A",[]),numbered(seq,"A"))}
    else{
      let anchor(j)={
        let k=seq.slice(0,j).enumerate().filter(((_,x))=>x not in ([],[ ]) and x.func()!=parbreak).map(x=>x.first()).last(default:none)
        if k!=none and seq.at(k).func()==(context []).func(){k}else{j}
      }
      for (i,j) in jj.enumerate(){
        let a=numbering("A",i+1)
        let at=anchor(j)
        let end=if i + 1 < jj.len() {anchor(jj.at(i+1))}else{seq.len()}
        let payload=seq.slice(j+1,end)
        if i==0{payload=seq.slice(0,at)+payload}
        next()
        seq.slice(at,j).join()
        keep-label(seq.at(j),h1(title(a,seq.at(j).body)))
        numbered(payload,a)
      }
    }
  }
  let postscript=slots.at(if b{"acknowledgements-blind"}else{"acknowledgements"},default:none)
  if postscript!=none and postscript!=[]{section(choose([后　　记],[Acknowledgement]),postscript)}
  let results=slots.at(if b{"publications-blind"}else{"publications"},default:none)
  if results!=none and results!=[]{
    section(choose([在学期间取得创新性成果情况],[Research Achievements Earned During the Candidacy Period]),align(center,results))
  }
  if phd and not b{
    for (k,title) in (("supervisor-report",choose([导师（组）对学位论文的评语],[Comments of Supervisor(s) on the Dissertation])),
      ("resolution",choose([答辩委员会决议书],[Resolution of Dissertation Defence Committee]))){
      if private(k+"_pdf")!=""{oni-embed-pdf-pages(private(k+"_pdf"),pages:(1,))}
      else if k in slots{section(title,align(center,slots.at(k)))}
    }
  }
}
