#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let keep-label(source,h) = {
    let tag=if source==none{none}else{source.at("label",default:none)}
    if tag==none{h}else{[#h#tag]}
  }
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors.map(a=>a.name)}
  let face=zh-serif
  let black=latin-serif.slice(0,-2)+zh-sans
  let sheet=(paper:"a4",margin:(left:28mm,right:25mm,top:28mm,bottom:22mm))
  let leaf(data)=page(..sheet,header:none,footer:none,numbering:none,data)
  let new()=pagebreak(weak:true)
  let cen(t,n:16pt,font:black,w:"bold")=align(center,block(width:100%,{
    set par(first-line-indent:0pt,leading:5pt,justify:false)
    text(t,font:font,size:n,weight:w)
  }))
  let kids(t)=if t.func()==[].func(){t.children}else{(t,)}
  let scheme(..ns)={
    let q=ns.pos()
    if q.len()==1{numbering("第一章",q.last())}
    else if q.len() <= 4{numbering("1.1.1.1",..q)}
    else{numbering("（1）",q.last())}
  }
  show:oni-academic-defaults
  set document(title:meta.title,author:authors)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3pt,spacing:0pt,justify:true)
  let doctorate=g("doctorate")==true
  let professional=g("professional")==true
  let typename=(if doctorate{"博士"}else{"硕士"})+(if professional{"专业"}else{""})+"学位论文"
  let kai=zh-kai
  let legal(t)=align(left,block({set par(first-line-indent:0pt);t}))
  leaf({
    set par(first-line-indent:0pt,justify:false,leading:7pt)
    align(right,text(typename,font:kai,size:16pt,weight:"bold"))
    v(32mm);cen(meta.title,n:26pt,font:face)
    v(19mm);if not blind{cen(authors.join("、"),n:26pt,font:face)}
    v(1fr)
    align(center,image("school-mark.png",width:62mm))
    v(9mm);if not blind{cen(g("cover_date"),n:18pt,font:face)};v(10mm)
  })
  leaf({
    set text(size:15pt);set par(first-line-indent:0pt,leading:4pt,justify:false)
    grid(columns:(1fr,1fr),row-gutter:4pt,column-gutter:12pt,
      [分类号：#g("cclass")],align(right,[学校代码：10593]),
      [密　级：#g("conf")],if blind{[]}else{align(right,[学　号：#g("student_id")])})
    v(15mm);cen(typename,n:22pt,font:kai)
    v(13mm);cen(meta.title,n:24pt,font:face)
    if g("title_en")!=""{v(3mm);cen(g("title_en"),n:22pt,font:latin-serif)}
    v(1fr)
    let rows=(
      ..(if blind{()}else{(
        ([作者姓名：],authors.join("、")),
        (if professional{[校内导师：]}else{[指导教师：]},g("advisor")),
        ..(if professional or g("coadvisor")!=""{((if professional{[行业导师：]}else{[合作导师：]},g("coadvisor")),)}else{()}),
      )}),
      (if professional{[专业学位类别：]}else{[专业名称：]},g("major")),
      ..(if professional{(([领　　域：],g("field")),)}else{()}),
      ([研究方向：],g("research")),
      ..(if blind{()}else{(([所在学院：],g("college")),)}),
    )
    align(center,block(width:85%,grid(columns:(7.5em,1fr),row-gutter:6pt,column-gutter:5pt,align:left+horizon,
      ..rows.map(((a,b))=>(a,block(width:100%,inset:(bottom:3pt),stroke:(bottom:.45pt))[#b])).flatten())))
    if not blind{
      v(9mm)
      set text(size:12pt)
      grid(columns:(1fr,1fr),column-gutter:6pt,[论文答辩日期：#g("defended")],[学位授予日期：#g("awarded")])
      v(3mm);[答辩委员会主席：#g("chair")]
    }
    v(10mm)
  })
  if not blind{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:range(1,calc.max(1,calc.floor(g("statement_pages")))+1))}
    else{leaf({
      v(12mm);cen([广西大学学位论文原创性和使用授权声明],n:16pt);v(12mm)
      [本人声明所呈交的论文，是本人在导师的指导下独立进行研究所取得的研究成果。除已特别加以标注和致谢的地方外，论文不包含任何其他个人或集体已经发表或撰写的研究成果，也不包含本人或他人为获得广西大学或其它单位的学位而使用过的材料。与本人一同工作的同事对本论文的研究工作所做的贡献均已在论文中作了明确说明。论文无抄袭、篡改、伪造等学术不端及代买、买卖论文等造假行为。所有引用或参考内容均标明出处。]
      v(6mm)
      [本人在导师指导下所完成的学位论文及相关的职务作品，知识产权归属广西大学。本人授权广西大学拥有学位论文的部分使用权，即：学校有权保存并向国家有关部门或机构送交学位论文的复印件和电子版，允许论文被查阅和借阅，可以将学位论文的全部或部分内容编入有关数据库进行检索和传播，可以采用影印、缩印或其它复制手段保存、汇编学位论文。]
      v(7mm)
      legal([本学位论文属于：#linebreak()□保密，在　　　年解密后适用授权。#linebreak()□不保密。#linebreak()（请在以上相应方框内打“√”）])
      v(11mm)
      legal(grid(columns:(1fr,1fr),row-gutter:4mm,
        [论文作者签名：],[日期：],[指导教师签名：],[日期：],[作者联系电话：#g("phone")],[电子邮箱：#g("email")]))
    })}
    if g("funding")!=""{leaf({cen([学位论文受资助项目说明]);v(10mm);g("funding")})}
  }
  let region(loc)={
    let b=query(<gxu-body>).at(0,default:none)
    if b!=none and loc.page()>=b.location().page(){"1"}else{"I"}
  }
  let folio(loc)=numbering(region(loc),..counter(page).at(loc))
  let chapter(loc)={
    let b=query(<gxu-body>).first().location()
    let hs=query(heading.where(level:1)).filter(h=>h.numbering!=none and h.location().page()>=b.page())
    let q=hs.filter(h=>h.location().page() <= loc.page()).at(-1,default:none)
    if q==none{(1,none)}else{(counter(heading).at(q.location()).first(),q)}
  }
  set heading(numbering:scheme)
  show heading:it=>context{
    let l=it.level
    let n=(16pt,14pt,12pt,12pt).at(l - 1,default:12pt)
    let f=if l <= 3{black}else{face}
    let label=if it.numbering==none{[]}else{[#numbering(it.numbering,..counter(heading).at(it.location()))#h(1em)]}
    if it.numbering==none{cen(it.body)}
    else if l==1{block(above:15pt,below:15pt,sticky:true,cen([#label#it.body],n:n))}
    else{block(above:if l==2{7.5pt}else{0pt},below:if l==2{7.5pt}else{0pt},sticky:true,align(left,text([#label#it.body],font:f,size:n,weight:if l <= 3{"bold"}else{"regular"})))}
  }
  let title(t,listed:true)=heading(t,numbering:none,outlined:listed)
  let toc=context{
    for e in query(heading).filter(x=>x.outlined and x.level <= 3){
      let mark=if e.numbering==none{[]}else{[#numbering(e.numbering,..counter(heading).at(e.location()))#h(1em)]}
      block(above:3pt,link(e.location(),pad(left:(e.level - 1)*2em,[#mark#e.body #box(width:1fr,repeat[.]) #folio(e.location())])))
    }
  }
  set page(..sheet,header:none,footer:context move(dx:-1.5mm,cen(folio(here()),n:10.5pt,font:latin-serif,w:"regular")),footer-descent:7mm,numbering:none)
  set par(first-line-indent:(amount:2em,all:true),leading:3pt,spacing:3pt,justify:true)
  counter(page).update(1)
  let have-abstract="abstract" in slots
  let have-english="abstract-en" in slots
  let zh-abstract()=if have-abstract{
    cen(meta.title,n:16pt)
    v(16pt);title([摘　要]);v(14pt)
    {set text(size:14pt);set par(leading:3.5pt);slots.abstract
    if meta.keywords_list.len()>0{
      v(14pt);legal([#text([关键词：],size:14pt,font:black,weight:"bold")#meta.keywords_list.join("　")])
    }}
    new()
  }
  let en-abstract()=if have-english{
    set text(font:latin-serif,lang:"en",size:14pt)
    if g("title_en")!=""{cen(upper(g("title_en")),n:16pt,font:latin-serif)}
    v(16pt);title([ABSTRACT]);v(14pt)
    pad(x:2.5em,{
      set par(first-line-indent:(amount:2em,all:true),leading:3.5pt)
      slots.at("abstract-en")
      if meta.keywords_en_list.len()>0{v(28pt);legal([#strong([KEY WORDS: ])#meta.keywords_en_list.join("; ")])}
    });new()
  }
  if g("abstract_en_first")==true{en-abstract();zh-abstract()}else{zh-abstract();en-abstract()}
  if have-abstract or have-english or kids(slots.body).any(x=>x.func()==heading){
    title([目　录],listed:false);v(12pt);{set par(first-line-indent:0pt);toc};new()
  }
  if "symbols" in slots{title([缩写、符号清单和术语表]);slots.symbols;new()}
  let counter-label(sel,n)=context{
    let all=query(sel)
    let loc=all.at(n - 1,default:none)
    if loc==none{[1-#n]}else{
      let bucket(l)={
        let a=query(<gxu-app-mark>).filter(x=>x.location().page() <= l.page()).len()
        if a>0{numbering("A",a)}else{chapter(l).first()}
      }
      let ch=bucket(loc.location())
      let seq=all.slice(0,calc.min(n,all.len())).filter(x=>bucket(x.location())==ch).len()
      [#(ch)-#seq]
    }
  }
  let fs=figure.where(kind:image)
  let ts=figure.where(kind:table)
  let eq=math.equation.where(block:true)
  let fnum(n)=counter-label(fs,n)
  let tnum(n)=counter-label(ts,n)
  let ennum(n)=counter-label(eq,n)
  if g("figure_lists")==true{
    let list(caption,kind)={
      title(caption)
      context for e in query(figure.where(kind:kind)).filter(q=>q.caption!=none){
        let n=counter(figure.where(kind:kind)).at(e.location()).first()
        let str=if kind==image{fnum(n)}else{tnum(n)}
        legal(link(e.location(),[#(if kind==image{[图]}else{[表]}) #str #e.caption.body #box(width:1fr,repeat[.]) #folio(e.location())]))
      }
      new()
    }
    list([插图清单],image);list([附表清单],table)
  }
  set page(header:context{
    let b=query(<gxu-body>).first().location()
    if here().page()>=b.page(){
      set text(font:kai,size:12pt);set par(first-line-indent:0pt,leading:3pt,justify:false)
      grid(columns:(auto,1fr),column-gutter:12pt,[广西大学#typename],align(right,meta.title))
      line(length:100%,stroke:.5pt)
    }
  },header-ascent:6mm)
  counter(page).update(1);[#metadata(none)<gxu-body>];counter(heading).update(0)
  show heading.where(level:1):it=>{
    if it.numbering!=none{new()}
    it
  }
  show figure.where(kind:image):set figure(supplement:[图],numbering:fnum)
  show figure.where(kind:table):set figure(supplement:[表],numbering:tnum)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt)
  set table(stroke:none,inset:(x:3pt,y:3pt),align:center+horizon)
  let tab(f)={
    show table:it=>{
      let row=it.children.at(0,default:none)
      if row!=none and row.func()==table.header and not it.children.any(x=>x.func()==table.hline){
        let continued=table.cell(colspan:row.children.len(),inset:0pt,context if here().page() > f.location().page(){
          let n=counter(figure.where(kind:table)).at(f.location()).first()
          block(width:100%,inset:(bottom:5pt),cen([表#tnum(n) #f.caption.body（续）],n:10.5pt,font:face))
        })
        table(columns:it.columns,table.header(continued,table.hline(stroke:1.5pt),..row.children,table.hline(stroke:1pt)),
          ..it.children.slice(1),table.hline(stroke:1.5pt))
      }else{it}
    }
    f
  }
  show figure.where(kind:table):f=>{
    if f.caption==none or f.body.func()!=[].func(){tab(f)}
    else{
      let extra=f.body.children.last()
      show figure.caption.where(position:top):it=>[
        #it
        #{
          show block.where(above:.35em):k=>if k.body.func()!=align{k.body}
          extra
        }
      ]
      show block.where(above:.35em):k=>if k.body.func()==align{k.body}
      tab(f)
    }
  }
  show figure.where(kind:image):f=>{
    let panels=kids(f.body).at(0,default:none)
    if panels==none or panels.func()!=grid{f}else{
      let uncell(z)=if z.func()==grid.cell{z.body}else{z}
      let pane(z)={
        let y=uncell(z)
        if y.func()==align{y}else if y.func()==[].func(){
          let child=y.children.find(x=>x.func()==figure and x.kind=="oni-subfigure")
          if child!=none and child.body.func()==align{child.body}else{none}
        }else{none}
      }
      let sub=pane(panels.children.first())
      if sub==none{f}else{
        let lines(z)=kids(pane(z).body)
        let panels-supported=panels.children.all(z=>pane(z)!=none and lines(z).len()>1)
        if not panels-supported{f}else{
          let legends=panels.children.map(z=>lines(z).slice(1).map(c=>if c.func()==block{c.body}else{c}).join()).join([；])
          show figure.caption.where(position:bottom):it=>[#it #block(above:3pt,align(center,legends))]
          show grid:g=>if g.children.len()==panels.children.len() and g.children.all(z=>pane(z)!=none){
            let mapped=g.children.enumerate().map(((i,z))=>{
              let item=lines(z).first()
              let content=block(width:100%,{
                set par(first-line-indent:0pt)
                align(left,text(size:10.5pt,weight:"bold",numbering("(a)",i+1)))
                align(center,item)
              })
              if uncell(z).func()==align{content}
              else{
                show figure.where(kind:"oni-subfigure"):v=>{
                  show align:a=>if a==pane(z){content}else{a}
                  v
                }
                uncell(z)
              }
            })
            grid(columns:g.columns,gutter:1em,..mapped)
          }else{g}
          f
        }
      }
    }
  }
  set math.equation(numbering:n=>[（#ennum(n)）],number-align:right)
  set footnote(numbering:"(1)")
  slots.body
  if slots.bibliography!=none{new();title([参考文献]);render-bib(slots.bibliography,size:12pt,leading:3pt)}
  if "appendix" in slots{
    let rows=kids(slots.appendix)
    let split=rows.any(x=>x.func()==heading and x.depth==1)
    let i=0
    if not split{new();[#metadata(none)<gxu-app-mark>];title([附录 A])}
    for x in rows{
      if x.func()==heading and x.depth==1{
        new()
        if x.body==[索引]{keep-label(x,title([索　引]))}
        else{i+=1;[#metadata(none)<gxu-app-mark>];keep-label(x,title([附录 #numbering("A",i) #x.body]))}
      }else{x}
    }
  }
  if not blind and "publications" in slots{new();title([作者在学期间所取得的科研成果]);slots.publications}
  if blind and g("anon_results")!=""{new();title([作者在学期间所取得的科研成果]);g("anon_results")}
  if not blind and "acknowledgements" in slots{
    new();title([致　谢]);{set text(font:zh-fangsong);slots.acknowledgements}
  }
  if not blind and g("spine")==true{
    leaf(layout(size=>{set par(spacing:0pt);
      let raw=stack(dir:ttb,..(typename+"　"+authors.join("、")+"　"+meta.title).clusters().map(ch=>box(height:16pt,text(ch,font:face,weight:"bold",size:16pt))))
      align(center,scale(y:calc.min(1,size.height/measure(raw).height)*100%,reflow:true,raw))
    }))
  }
}
