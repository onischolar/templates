#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve the original manuscript heading label on the real semantic heading.
  let labeled(h, target:none) = if target==none {h} else {[#h#target]}

  let level=if meta.at("degree",default:"academic")=="doctoral"{"博士"}else{"硕士"}
  let blind=meta.is_blind
  let g(k)=meta.at(k,default:"")
  let p(k)=if blind{""}else{g(k)}
  let s(k)=slots.at(k,default:[])
  let author=if blind{""}else{meta.authors.map(a=>a.name).join("、")}
  let auth-en=if blind{""}else if p("author_en")!=""{p("author_en")}else{meta.authors.map(a=>a.at("name_en",default:a.name)).join(", ")}
  let margins=(x:28mm,top:45mm,bottom:28mm)
  let title(t,n,font:zh-sans,weight:"bold")=align(center,text(t,size:n,font:font,weight:weight))
  let mark(s)=[#metadata(s)<tj-head>]
  let red=rgb("#ff0000")
  let header={
    if not blind{title(text(fill:red)[华 中 科 技 大 学 #level 学 位 论 文],16pt,font:zh-kai);v(3pt);line(length:100%,stroke:1pt+red);v(1pt);line(length:100%,stroke:1pt+red)}
  }
  let footer(f)=context {line(length:100%,stroke:.5pt+red);v(3pt);align(center,text(size:9pt,font:latin-serif,fill:red,counter(page).display(f)))}
  set document(title:meta.title,author:if blind{()}else{meta.authors.map(a=>a.name)})
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),leading:8pt,spacing:8pt,justify:true)
  let naked(c)=page(paper:"a4",margin:(x:28mm,y:28mm),header:none,footer:none,c)
  let cover-fields(rows,x,colon-x,value-x,mark,gutter)=block(width:100%,inset:(left:x - 28mm),grid(columns:(colon-x - x,value-x - colon-x,1fr),row-gutter:gutter,align:left+top,..rows.map(((k,v))=>(k,mark,v)).flatten()))
  if not blind{
    naked({
      set par(first-line-indent:0pt,leading:7pt,spacing:7pt,justify:false)
      grid(columns:(1fr,1fr),row-gutter:8pt,[分类号　#g("clc")],align(right,[学号　#p("student_id")]),
        [学校代码　10487],align(right,[密级　#g("security")]))
      v(73pt);title([#level 学位论文],32pt)
      let square(checked)=box(baseline:1pt,rect(width:9pt,height:9pt,stroke:.65pt,
        if checked{align(center+horizon,text(size:8pt,font:latin-serif)[✓])}))
      v(13pt);title([（学术型　#square(true)　专业型　#square(false)）],16pt,font:zh-serif,weight:"regular");v(32pt)
      title(meta.title,22pt);v(1fr)
      text(size:16pt,cover-fields((([学位申请人],author),([学 科 专 业],g("major")),([指 导 老 师],p("supervisor")),([副 导 师],p("additional")),([答 辩 日 期],g("date_zh"))),159.42pt,258.68pt,315.42pt,[：],12pt))
      v(79pt)
    })
    if level=="博士"{
      if p("committee_pdf")!=""{oni-embed-pdf-pages(p("committee_pdf"),pages:(1,))}
      else{naked({v(45pt);title([答辩委员会],18pt);v(24pt)
        let members=p("members").split(regex("[;；]")).filter(s=>s!="")
        table(columns:(38mm,1fr),align:left,stroke:none,inset:8pt,table.header([职务],[姓名、职称、单位]),
          [主席],p("chair"),..(if members.len()==0{([委员],[])}else{members.map(x=>([委员],x)).flatten()}))
      })}
    }
    if g("title_en")!="" or s("abstract-en")!=[]{naked({
      set text(font:latin-serif,size:14pt,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
      v(38pt);title(if level=="博士"{[A Dissertation Submitted in Partial Fulfillment of The Requirements for The Degree of #g("degree_en")]}else{[A Thesis Submitted in Partial Fulfillment of The Requirements for The Degree of #g("degree_en")]},15pt,font:latin-serif)
      v(45pt);title(g("title_en"),19pt,font:latin-serif);v(1fr)
      cover-fields((([Candidate],auth-en),([Major],g("major_en")),([Supervisor],p("supervisor_en"))),109.8pt,194.88pt,266.49pt,[:],10pt)
      v(1fr);title([Huazhong University of Science and Technology],15pt,font:latin-serif)
      v(6pt);title([Wuhan 430074, P. R. China],14pt,font:latin-serif);v(6pt);title(g("date_en"),14pt,font:latin-serif);v(37pt)
    })}
    if p("statement_pdf")!=""{oni-embed-pdf-pages(p("statement_pdf"),pages:if meta.at("two_page_statement",default:false){(1,2)}else{(1,)})}
    else{naked({
      v(30pt);title([独创性声明],18pt);v(15pt)
      [本人声明所呈交的学位论文是我个人在导师指导下进行的研究工作及取得的研究成果。尽我所知，除文中已经标明引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的研究成果。对本文的研究做出贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律结果由本人承担。]
      v(12pt);align(right,[学位论文作者签名：　　　　　#parbreak()日期：　　年　月　日])
      v(26pt);title([学位论文版权使用授权书],18pt);v(15pt)
      [本学位论文作者完全了解学校有关保留、使用学位论文的规定，即：学校有权保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。本人授权华中科技大学可以将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编本学位论文。]
      parbreak();[本论文属于：保密 □，在　　　年解密后适用本授权书。]
      parbreak();[　　　　　　不保密 □。]
      v(14pt);align(center,[学位论文作者签名：　　　　　　指导教师签名：　　　　　])
    })}
  }
  set page(paper:"a4",margin:margins,header:header,footer:footer("I"),numbering:"I",header-ascent:10mm,footer-descent:7mm)
  counter(page).update(1)
  show heading: it=>context{
    let d=calc.min(4,it.level)
    let nums=counter(heading).at(it.location())
    let prefix=if it.numbering==none{[]}else{[#numbering(it.numbering,..nums)#h(1em)]}
    let sz=(16pt,14pt,12pt,12pt).at(d - 1)
    let a=(16pt,12pt,8pt,8pt).at(d - 1)
    let b=(12pt,6pt,5pt,5pt).at(d - 1)
    set par(first-line-indent:0pt,justify:false,leading:.15em,spacing:.15em)
    block(width:100%,above:a,below:b,sticky:true,align(if it.numbering==none{center}else{left},
        text([#prefix#it.body],font:if it.body==[Abstract]{latin-sans}else{zh-sans},size:sz,weight:if d==1{"bold"}else{"regular"})))
  }
  let section(k,v,outlined:true,new:true)={
    if new{pagebreak(weak:true)}
    mark(k);heading(k,numbering:none,outlined:outlined);v
  }
  let words(en,w)=if w.len()>0{
    v(8pt);block({set par(first-line-indent:0pt);strong(if en{[Key Words: ]}else{[关键词：]});w.join(if en{", "}else{"，"})})
  }
  if s("preface")!=[]{section([前言],s("preface"))}
  if s("abstract")!=[]{section([摘要],{s("abstract");words(false,meta.keywords_list)})}
  if s("abstract-en")!=[]{section([Abstract],{set text(font:latin-serif);s("abstract-en");words(true,meta.keywords_en_list)})}
  section([目录],{
    show outline.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    outline(title:none,depth:3,indent:24pt)
  },outlined:false)
  if s("symbols")!=[]{section([符号说明],{set text(size:10.5pt,top-edge:1em,bottom-edge:0pt);set par(leading:5.5pt,spacing:5.5pt);s("symbols")},outlined:false)}
  pagebreak(weak:true);set page(numbering:"1",footer:footer("1"));counter(page).update(1)
  set heading(numbering:"1.1")
  set footnote(numbering:n=>context{
    let entries=query(footnote)
    let ph=entries.at(n - 1,default:none)
    if ph==none{numbering("1",n)}else{numbering("1",entries.slice(0,n).filter(e=>e.location().page()==ph.location().page()).len())}
  })
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3.5pt,spacing:3.5pt)
  set figure.caption(separator:h(1em))
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(gap:6pt)
  show figure.where(kind:image):set figure(gap:6pt)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let chapters(c,appendix:false)={
    let xs=if c.func()==[].func(){c.children}else{(c,)}
    let is-top(x)=x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1
    let main=xs.enumerate().filter(((i,x))=>is-top(x)).map(q=>q.first())
    let unit(a,n)={
      let part(i)=if appendix{numbering("A.1",n,i)}else{numbering("1.1",n,i)}
      show figure.where(kind:image):set figure(supplement:[图],numbering:part)
      show figure.where(kind:table):set figure(supplement:[表],numbering:part)
      set math.equation(numbering:i=>[(#part(i))],supplement:[式])
      a.join()
    }
    if main.len()==0{
      if appendix{
        mark([附录]);heading([附录],numbering:none)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      unit(xs,1)
    }else{
      let intro=xs.slice(0,main.first())
      if not appendix and intro.len()>0{unit(intro,1)}
      for (k,i) in main.enumerate(){
        if k>0{pagebreak(weak:true)}
        let h=xs.at(i)
        let n=k + 1
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        if appendix{
          if k==0 and intro.len()>0 and repr(intro.last().func())=="context"{intro.pop()}
          mark([附录 #numbering("A",n) #h.body]);labeled(heading([附录 #numbering("A",n) #h.body],numbering:none),target:h.at("label",default:none))
        }else{mark(h.body);h}
        let tail=xs.slice(i+1,main.at(k+1,default:xs.len()))
        unit(if appendix and k==0{intro+tail}else{tail},n)
      }
    }
  }
  chapters(s("body"))
  if s("conclusions")!=[]{let section-content=s("conclusions")
    let section-nodes=if section-content.has("children"){section-content.children}else{(section-content,)}
    let section-titled=section-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if section-titled {
      pagebreak(weak:true);mark([结论]);
      for it in section-nodes {
        if it.func()==heading and it.depth==1{{set heading(numbering:none,outlined:true);it}}else{it}
      }
    } else { section([结论],s("conclusions")) }}
  if not blind and s("acknowledgements")!=[]{section([致谢],s("acknowledgements"))}
  if s("bibliography") not in (none,[]){section([参考文献],render-bib(s("bibliography"),size:10.5pt,leading:5.5pt,entry-spacing:5.5pt,hanging-indent:21pt))}
  if not blind and s("publications")!=[]{section([附录1　攻读学位期间发表的学术论文],s("publications"))}
  if s("appendix")!=[]{pagebreak(weak:true);chapters(s("appendix"),appendix:true)}
}
