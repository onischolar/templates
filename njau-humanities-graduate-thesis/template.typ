#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let sheet=(paper:"a4",margin:(x:27mm,y:32mm))
  let face=latin-serif+zh-serif
  let g(k)=meta.at(k,default:"")
  let anonymous=meta.is_blind
  let p(k)=if anonymous{""}else{g(k)}
  let ns=if anonymous{()}else{meta.authors.map(a=>a.name)}
  let author=ns.join("、")
  let human=true
  let chapter(..xs)={let levels=xs.pos();if levels.len()==1{[第 #levels.first() 章]}else{numbering("1.1",..levels)}}
  let root(x)=x.func()==heading and x.depth==1
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)}
  let split-caption(c)={
    let before=[];let after=none
    for x in nodes(c){
      if after!=none{after+=x}
      else if x.func()==text and x.text.contains("｜"){
        let v=x.text.split("｜")
        before+=text(v.first());after=text(v.slice(1).join("｜"))
      }else{before+=x}
    }
    (before,after)
  }
  let cen(body,n:12pt,font:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:6pt,justify:false)
    text([#body],size:n,font:font,weight:w)
  })
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,{set par(spacing:0pt);c})
  let stamp(loc)={
    let start=query(<njau-body>).at(0,default:none);let front=query(<njau-abstract>).at(0,default:none)
    if start!=none and loc.page()>=start.location().page(){"1"}
    else if front!=none and loc.page()>=front.location().page(){"I"}
    else{"i"}
  }
  let blank(pg)=query(<njau-before>).zip(query(<njau-after>)).any(((a,b))=>a.location().page() < pg and pg < b.location().page())
  let folio=context if not blank(here().page()){align(if calc.odd(here().page()){right}else{left},
    text(counter(page).display(stamp(here())),size:10.5pt,font:face))}
  show:oni-academic-defaults
  set document(title:meta.title,author:ns)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  let phd=g("doctoral")==true
  let pro=g("professional")==true
  let degree=if phd{"博士"}else{"硕士"}
  let under(x,n:14pt)=block(width:100%,inset:(bottom:3pt),stroke:(bottom:.4pt),cen(x,n:n))
  let back()=leaf(box(width:0pt,height:0pt))
  leaf({
    grid(columns:(25mm,1fr,auto),align:top,
      image("seal.jpg",width:24mm),[],
      grid(columns:(auto,26mm),column-gutter:4pt,row-gutter:4pt,
        [分类号],under(g("class_code"),n:10.5pt),[学　号],under(p("student_id"),n:10.5pt)))
    v(10pt);align(center,image("wordmark.jpg",width:83mm))
    v(6pt);cen((if pro{"专业学位"}else{""})+degree+"学位论文",n:if pro{24pt}else{30pt},w:"bold")
    v(1fr);cen(meta.title,n:18pt,font:zh-sans,w:"bold")
    if g("subtitle")!=""{v(6pt);cen(g("subtitle"),n:16pt,font:zh-sans,w:"bold")}
    v(1fr);cen(author,n:16pt);v(1fr)
    let rows=if pro{
      (("第一导师",p("advisor")),("第二导师",p("coadvisor")),("学位类别",g("degree_type")),
        (if phd{"领域名称"}else{"专业领域"},g("major2")),("研究方向",g("research")),("答辩日期",p("date")))
    }else{
      (("指导教师",p("advisor")),("学科门类",g("degree_type")),("一级学科",g("major")),
        ("二级学科",g("major2")),("研究方向",g("research")),("答辩日期",p("date")))
    }
    align(center,grid(columns:(auto,80mm),column-gutter:7pt,row-gutter:11pt,
      ..rows.map(((k,v))=>(text(k,size:14pt),under(v))).flatten()))
  });back()
  leaf({
    set text(hyphenate:false)
    let words(x,n:14pt)=cen(x,n:n,font:latin-serif,w:"bold")
    words(g("title_en"),n:16pt);v(1fr)
    words([By]);v(6pt);words(upper(p("student_en")));v(1fr)
    words(if phd{[A Dissertation]}else if pro{[A Thesis(Special Report)]}else{[A Thesis]})
    v(5pt);words([Presented to the Nanjing Agricultural University]);v(5pt)
    words([in Partial Fulfillment of the Requirements]);v(5pt)
    if phd and pro{words([for the #g("degree_type_en")])}
    else{
      words([for the Degree of]);v(5pt)
      words(if phd{[Doctor of Philosophy]}else if pro{[Professional #g("degree_type_en")]}else{[Master of #g("degree_type_en")]})
    }
    if phd and not pro and g("degree_type_en")!=""{v(5pt);words([in]);v(5pt);words(g("degree_type_en"))}
    if g("major_en")!=""{v(5pt);words([in]);v(5pt);words(g("major_en"))}
    v(5pt);words([Supervised by]);v(5pt);words(p("advisor_en"));v(1fr)
    words([Nanjing Agricultural University]);v(5pt);words([Nanjing, China])
    v(12pt);words(p("date_en"))
  });back()
  if not anonymous{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{leaf({
      cen([原创性声明],n:18pt,font:zh-sans,w:"bold");v(15pt)
      [本人郑重声明：所呈交的学位论文，是本人在导师的指导下，独立进行研究工作所取得的成果。除文中已经注明引用的内容外，本论文不包含任何其他个人或集体已经发表或撰写过的作品成果。对本文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本人完全意识到本声明的法律结果由本人承担。]
      v(16pt);[学位论文作者（需亲笔）签名：　　　　　年　　月　　日]
      v(1fr);cen([学位论文版权使用授权书],n:18pt,font:zh-sans,w:"bold");v(15pt)
      [本学位论文作者完全了解学校有关保留、使用学位论文的规定，同意学校保留并向国家有关部门或机构送交论文的复印件和电子版，允许论文被查阅和借阅。本人授权南京农业大学可以将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存和汇编学位论文。]
      v(9pt);[保密□，在＿＿＿＿年解密后适用本授权书。本学位论文属于不保密□。]
      v(5pt);[（请在以上方框内打“√”）];v(13pt)
      [学位论文作者（需亲笔）签名：　　　　　年　　月　　日];v(10pt)
      [导师（需亲笔）签名：　　　　　　　　　年　　月　　日]
      v(1fr)
    })}
    back()
    if g("committee")!="" or "committee" in slots{
      leaf({
        cen([学位论文答辩委员会成员名单],n:18pt,font:zh-sans,w:"bold");v(16pt)
        if g("committee")!=""{
          let rows=g("committee").split(";").map(x=>{
            let r=x.split("|");(r+("",)*5).slice(0,5).map(x=>text(x))
          })
          table(columns:(.9fr,.9fr,1fr,1.5fr,1fr),align:center+horizon,inset:7pt,
            table.header([姓名],[职称],[博导/硕导],[所在单位],[成员类别]),..rows.flatten())
        }else{slots.committee}
        if g("date")!=""{v(10pt);align(right,[答辩日期：#g("date")])}
      });back()
    }
  }
  set heading(numbering:chapter)
  show heading: it=>{
    let l=it.level
    set text(font:zh-sans,weight:"bold",size:(18pt,15pt,14pt,12pt).at(l - 1,default:12pt))
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    align(if l==1{center}else{left},block(above:6pt,below:8pt,sticky:true,it))
  }
  let new()=pagebreak(weak:true);let recto()={ [#metadata(none)<njau-before>];pagebreak(weak:true,to:"odd");[#metadata(none)<njau-after>] }
  let title(t,c,listed:true)={new();heading(t,numbering:none,outlined:listed);c}
  let kw(tag,x,sep,f,gap)=if x.len()>0{
    v(gap);block({set par(first-line-indent:0pt,justify:false);text(tag,font:f,size:14pt,weight:"bold");x.join(sep)})
  }
  let body=nodes(slots.body)
  let header=context if not blank(here().page()) {
    set par(spacing:0pt)
    let hs=query(heading.where(level:1));let a=query(<njau-appendices>).at(0,default:none)
    let recent=hs.filter(x=>x.location().page()<=here().page()).at(-1,default:none)
    let h=if a!=none and a.location().page()<=here().page() and (recent==none or recent.location().page() < a.location().page()){query(heading.where(level:2,numbering:none).after(a.location())).filter(x=>x.location().page()<=here().page()).at(-1,default:recent)}else{recent}
    let start=query(<njau-body>).first(default:none);let body-nohead=start!=none and here().page()>=start.location().page() and (h==none or h.location().page() < start.location().page())
    let lead=if body-nohead{meta.title}else if h==none{[目录]}else if h.numbering==none{h.body}else{
      [#numbering(h.numbering,..counter(heading).at(h.location()))　#h.body]
    }
    cen(if calc.odd(here().page()){lead}else{meta.title},n:10.5pt);v(2pt);line(length:100%,stroke:.45pt)
  }
  show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
    #text(it.body(),font:if it.level==1 and it.element.func()==heading{zh-sans}else{face})
    #h(.35em)#box(width:1fr,it.fill)#h(.35em)#context numbering(stamp(it.element.location()),..counter(page).at(it.element.location()))
  ]))
  set page(..sheet,header:header,header-ascent:12mm,footer:folio,footer-descent:8mm,numbering:none)
  if body.any(root){
    counter(page).update(1)
    cen([目录],n:16pt,font:zh-sans,w:"bold");v(24pt)
    outline(title:none,depth:3,indent:2em)
    if g("catalogs")==true{
      title([图目录],outline(title:none,target:figure.where(kind:image)),listed:false)
      title([表目录],outline(title:none,target:figure.where(kind:table)),listed:false)
      if "appendix" in slots{title([附录目录],{
        context{
          let marker=query(<njau-appendices>).at(0,default:none)
          let hs=if marker==none{()}else{query(heading.where(level:2,numbering:none).after(marker.location()))}
          for x in hs{
            link(x.location(),[#x.body #box(width:1fr,repeat[.]) #counter(page).at(x.location()).first()])
            parbreak()
          }
        }
      },listed:false)}
    }
  }
  if "abstract" in slots or "abstract-en" in slots or "symbols" in slots{
    recto();counter(page).update(1);[#metadata(none)<njau-abstract>]
    if "abstract" in slots{
      cen(meta.title,n:18pt,font:zh-sans,w:"bold")
      heading([摘要],numbering:none)
      set text(font:zh-kai)
      slots.abstract;kw([关键词：],meta.keywords_list,"；",zh-sans,12pt)
    }
    if "abstract-en" in slots{
      recto();cen(upper(g("title_en")),n:16pt,font:latin-serif,w:"bold")
      heading(text([ABSTRACT],font:latin-serif,size:14pt,weight:"bold"),numbering:none)
      slots.at("abstract-en");kw([KEYWORDS: ],meta.keywords_en_list.map(lower),"; ",latin-serif,24pt)
    }
    if "symbols" in slots{
      recto();title([符号及缩略语的说明],block(inset:(left:2em),slots.symbols))
    }
  }
  recto();counter(page).update(1);[#metadata(none)<njau-body>]
  counter(heading).update(0)
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:latin-serif.slice(0, -2) + zh-sans,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:it=>{
    let (cn,en)=split-caption(it.body)
    if en==none or it.numbering==none{it}
    else{context {
      let n=it.counter.display(it.numbering)
      let table-cap=it.kind==table
      let zh=if table-cap{"表"}else{"图"}
      let english=if table-cap{"Tab."}else{"Fig."}
      cen([#zh #n#h(.5em)#cn],n:10.5pt,font:latin-serif.slice(0, -2) + zh-sans,w:"bold")
      cen([#english #n#h(.5em)#en],n:10.5pt,font:latin-serif.slice(0, -2) + zh-sans,w:"bold")
    }}
  }
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table): f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          block(above:0pt,below:0pt,inset:(bottom:6pt),cen([续表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))],n:10.5pt,font:zh-sans,w:"bold"))
        })
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1.2pt),..h.children,
          table.hline(stroke:.5pt)),..it.children.slice(1),table.hline(stroke:1.2pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:if human{(x,y)=>if x==0{left+horizon}else{center+horizon}}else{center+horizon},inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right,numbering:n=>[（#n）])
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  set footnote.entry(separator:line(length:52.5mm,stroke:1pt))
  set footnote(numbering:i=>context {
    let ns=query(footnote)
    let n=ns.at(i - 1,default:none)
    let j=if n==none{1}else{ns.slice(0,i).filter(x=>x.location().page()==n.location().page()).len()}
    if j<=20{("①②③④⑤⑥⑦⑧⑨⑩⑪⑫⑬⑭⑮⑯⑰⑱⑲⑳".clusters()).at(j - 1)}else{str(j)}
  })
  let series(xs,app:false)={
    let i=0;let first=if app{xs.position(root)}else{none}
    for (idx,x) in xs.enumerate(){
      if first!=none and idx < first{continue}
      if root(x){
        recto();i+=1
        if not human or app{counter(math.equation).update(0)}
        counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
        if app{
          let prefix=if idx==first{xs.slice(0,idx)}else{()}
          if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
          let h=heading([附录 #numbering("A",i)　#x.body],level:2,numbering:none)
          let tag=x.at("label",default:none);if tag==none{h}else{[#h#tag]}
          {set math.equation(numbering:k=>[（#numbering("A-1",i,k)）]);set figure(numbering:k=>numbering("A-1",i,k));prefix.join()}
        }else{x}
      }else{
        let j=calc.max(i,1)
        let f=if app{"A-1"}else{"1-1"}
        set math.equation(numbering:k=>[（#(if human and not app{str(k)}else{numbering(f,j,k)})）])
        set figure(numbering:k=>numbering(f,j,k))
        x
      }
    }
  }
  series(body)
  if slots.bibliography!=none and slots.bibliography!=[]{
    let src=slots.bib_entries
    let chinese(e)=e.lang.starts-with("zh")
    let rank(e)={
      let zh=chinese(e)
      let k=e.type
      if k in ("post","post-weblog","webpage","article-newspaper"){4}
      else if k in ("legislation","standard","regulation"){5}
      else if k in ("book","entry","entry-encyclopedia","entry-dictionary"){if zh{0}else{2}}
      else if k in ("article-journal","thesis","chapter","paper-conference","article","report"){if zh{1}else{3}}
      else{6}
    }
    let ordered=if human{(0,1,2,3,4,5,6).map(i=>src.filter(e=>rank(e)==i)).flatten()}
      else{src.filter(chinese)+src.filter(e=>not chinese(e))}
    let content=if human{
      oni-bib-default(mode:"hanging",entries:ordered.enumerate().map(((i,e))=>(..e,label:[\[#(i + 1)\]])))
    }else{oni-bib-default(mode:"hanging",entries:ordered)}
    recto();title([参考文献],render-bib(slots.at("bib_manual", default: none)+if ordered.len()>0{content}else{[]},size:10.5pt,leading:9.5pt,entry-spacing:0pt))
  }
  if "appendix" in slots{
    recto();[#metadata(none)<njau-appendices>];let xs=nodes(slots.appendix)
    if not xs.any(root){heading([附录],numbering:none)}
    series(xs,app:true)
  }
  if not anonymous{
    if "acknowledgements" in slots{recto();title([致谢],slots.acknowledgements)}
    if "publications" in slots{recto();title([攻读学位期间取得的学术成果目录],text(slots.publications,size:10.5pt))}
    if g("spine")==true{
      leaf({
        let vertical(x)=align(center,stack(dir:ttb,spacing:0pt,..x.clusters().map(c=>text(c,size:15pt,weight:"bold"))))
        align(center,grid(columns:(auto,)*calc.max(1,calc.ceil(meta.title.clusters().len()/23)),column-gutter:4pt,
          ..meta.title.clusters().chunks(23).map(c=>vertical(c.join()))))
        v(1fr);align(center,grid(columns:(auto,)*calc.max(1,calc.ceil(author.clusters().len()/12)),column-gutter:4pt,..author.clusters().chunks(12).map(c=>vertical(c.join()))));v(1fr);vertical("南京农业大学")
      })
    }
  }
}
