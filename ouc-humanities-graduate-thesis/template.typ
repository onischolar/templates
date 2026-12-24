#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let sheet=(paper:"a4",margin:25mm);let face=latin-serif+zh-serif
  let g(k)=meta.at(k,default:"");let sw(k)=meta.at(k,default:false)
  let blind=meta.is_blind;let phd=sw("doctoral");let pro=sw("professional")
  let eng=sw("english_manuscript");let chinese-sections=not eng and not sw("arabic_sections")
  let degree=if phd{"博士"}else{"硕士"};let dtype=if pro{"专业学位"}else{"学术学位"}
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let nodes(c)=if c.func()==[].func(){c.children}else{(c,)};let split-caption(c)={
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
  let root(x)=x.func()==heading and x.depth==1
  let new()=pagebreak(weak:true);let cen(c,n:16pt,f:zh-sans,w:"regular")=align(center,{
    set par(first-line-indent:0pt,spacing:0pt,leading:5pt,justify:false)
    text(c,font:f,size:n,weight:w)
  })
  show: oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
  let leaf(c)=page(..sheet,header:none,footer:none,numbering:none,c)
  let field(k,v,w:true)=(text(k,font:if w{zh-sans}else{zh-serif}),block(width:100%,stroke:(bottom:.45pt),v))
  let cn=if g("subtitle")==""{[ #meta.title ]}else{[#meta.title #linebreak() ——#g("subtitle")]}
  let people=(("作　　者：",names.join("、")),("指导教师：",if blind{""}else{g("advisor")}))
  let data=people+ (if phd and pro{(("合作导师：",if blind{""}else{g("coadvisor")}),)}else{()}) + (("学位类型：",dtype),("专业名称：",g("subject")),("研究方向：",g("research")))
  let fields(xs,rule:true)=grid(columns:(35mm,1fr),row-gutter:6pt,align:left+horizon,
    ..xs.map(((k,v))=>if rule{field(k,v)}else{(text(k,font:zh-sans),v)}).flatten())
  let art=if not phd{"master.jpg"}else if pro{"phd-professional.jpg"}else{"phd-academic.jpg"}
  page(..sheet,background:if not blind{image(art,width:100%,height:100%,fit:"stretch")},header:none,footer:none,numbering:none,{
    set text(size:14pt)
    set par(first-line-indent:0pt,spacing:0pt,leading:3pt,justify:false)
    if blind{v(16mm);cen([#(degree)学位论文],n:30pt,w:"bold");v(37mm)}
    else{v(66mm)}
    if g("secret")!=""{align(right,text([密级：#g("secret")],size:10.5pt));v(3pt)}
    pad(left:13mm,right:13mm,fields((("论文题目：",cn),("英文题目：",g("title_en")))+data))
    if g("completed")!=""{v(12pt);cen(g("completed"),n:14pt)}
  })
  if not blind and sw("spine"){
    leaf(align(center+horizon,block(width:22mm,height:216mm,{
      let vertical(s)=stack(dir:ttb,spacing:1pt,..s.clusters().map(c=>cen(c,n:14pt)))
      vertical(meta.title);v(1fr);vertical(names.join("、"));v(1fr);vertical("中国海洋大学")
    })))
  }
  let one-sided(c)={leaf(c);leaf([])}
  if not blind{
    one-sided({
      set par(first-line-indent:0pt,spacing:0pt,leading:7pt)
      grid(columns:(1fr,1fr),row-gutter:6pt,
        [分类号：#g("class_code")],[学校代码：10423],[UDC：#g("udc")],[学　　号：#g("student_id")])
      v(1fr);cen(cn,n:22pt,w:"bold");v(18pt);cen(g("title_en"),n:22pt,f:latin-serif,w:"bold")
      if sw("same_level") and not phd{v(18pt);cen([（同等学力）])}
      v(1fr)
      text(size:14pt,pad(left:33mm,fields(data+(("授予学位单位：","中国海洋大学"),),rule:false)))
      v(1fr);cen([日期：#g("completed")],n:12pt,f:face)
    })
    if g("committee_pdf")!=""{oni-embed-pdf-pages(g("committee_pdf"));leaf([])}
    else{one-sided({
      v(24pt);cen([学位论文答辩委员会]);v(18pt)
      set table(inset:7pt,align:center+horizon)
      let members=if g("committee")==""{("", "", "", "")}else{g("committee").split(";")}
      let rows=members.enumerate().map(((i,r))=>{
        let v=r.split("|")
        (if i==0{[主席]}else{[委员]},v.at(0,default:""),v.at(1,default:""),v.at(2,default:""),[])
      }).flatten()
      table(columns:(25mm,27mm,37mm,1fr,24mm),
        [答辩时间],table.cell(colspan:4,g("defense_date")),
        [答辩地点],table.cell(colspan:4,g("defense_place")),
        table.cell(colspan:5)[答辩委员会组成],
        [组成],[姓名],[专业技术职务],[工作单位],[签名],
        ..rows)
    })}
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"));leaf([])}
    else{one-sided({
      set par(leading:6pt,spacing:6pt)
      v(24pt);cen([学位论文独创声明]);v(18pt)
      [本人所呈交的学位论文是本人在导师指导下进行的研究工作及取得的研究成果。除了文中加以标注和致谢的地方外，论文中不包含其他人已经发表或撰写过的研究成果，也不包含为获得　　　　　　　　　或其他教育机构的学位或证书使用过的材料。对本文的研究作出重要贡献的个人和集体，均已在文中以明确方式标明。本声明的法律责任由本人承担。]
      v(24pt);[学位论文作者签名：　　　　　　　　　日期：　　年　　月　　日]
      v(24pt);line(length:100%,stroke:.5pt+black);v(24pt);cen([学位论文版权使用授权书]);v(18pt)
      [本学位论文作者完全了解国家有关保留、使用学位论文的法律、法规和学校有关规定，并同意以下事项：]
      parbreak();[1. 学校有权保留并向国家有关部门或机构送交本学位论文的复印件和电子版，允许论文被查阅和借阅；]
      parbreak();[2. 学校可以将本学位论文的全部或部分内容编入有关数据库进行检索，可以采用影印、缩印或扫描等复制手段保存、汇编本学位论文；]
      parbreak();[3. 学校可以基于教学及科研需要合理使用本学位论文。]
      parbreak();[需保密的学位论文在解密后适用本授权书。]
      v(24pt);[学位论文作者签名：　　　　　　　　　导师签名：]
      parbreak();[日期：　　年　　月　　日　　　　　　日期：　　年　　月　　日]
    })}
  }
  let roman(loc)={
    let body=query(<ouc-body>).at(0,default:none)
    body==none or loc.page() < body.location().page()
  }
  let folio(loc)=numbering(if roman(loc){"I"}else{"1"},..counter(page).at(loc))
  let is-blank(loc)=(not (nodes(slots.body).any(root) or "abstract" in slots or "abstract-en" in slots or "symbols" in slots) and roman(loc)) or (query(<ouc-body>).any(x=>x.location().page()==loc.page()+1) and query(<ouc-before-body>).any(x=>x.location().page()==loc.page() - 1))
  let header=context if not is-blank(here()){
    stack(dir:ttb,spacing:3pt,cen(if calc.odd(counter(page).get().first()){
      [中国海洋大学#(degree)学位论文]
    }else{meta.title},n:10.5pt,f:face),line(length:100%,stroke:.5pt))
  }
  let foot=context if not is-blank(here()){cen(folio(here()),n:10.5pt,f:latin-serif)}
  let chapter(..xs)={
    let p=xs.pos()
    let n=p.last()
    if chinese-sections{
      let k=numbering("一",n)
      (([第#(k)章], [第#(k)节], [#(k)、], [（#k）])).at(calc.min(4,p.len()) - 1)
    }else if eng and p.len()==1{[Chapter #n]}else{numbering("1.1",..p)}
  }
  set heading(numbering:chapter)
  show heading: it=>{
    let l=it.level
    set text(font:zh-sans,weight:if l==1{"bold"}else{"regular"},size:(16pt,14pt,12pt).at(l - 1,default:12pt))
    set par(first-line-indent:0pt,spacing:0pt,leading:4pt,justify:false)
    let display=if chinese-sections and it.numbering==chapter{
      context [#counter(heading).display(chapter)#h(if l==3{0pt}else{.5em})#it.body]
    }else{it}
    align(if l==1{center}else{left},block(sticky:true,above:if l < 3{24pt}else{12pt},
      below:if l==1{18pt}else{6pt},display))
  }
  let section(t,c,track:true)={
    new();heading(t,outlined:track,numbering:none);c
  }
  let kw(t,x,s)=if x.len()>0{block({set par(first-line-indent:0pt);strong(t);x.join(s)})}
  let cn-short=[摘 #h(4*.25em) 要];let results=[攻读#(degree)学位期间取得的研究成果]
  let ap-title(letter,c)=[附录 #letter#h(.5em)#c]
  set page(..sheet,footer:foot,footer-descent:14.3mm,numbering:none)
  counter(page).update(1)
  if "abstract" in slots{
    heading(cn-short,numbering:none)
    slots.abstract;kw([关键词：],meta.keywords_list,"；")
  }
  if "abstract-en" in slots{
    new()
    show heading:set text(font:latin-serif)
    heading([ABSTRACT],numbering:none)
    set text(font:latin-serif,lang:"en")
    slots.at("abstract-en");kw([Key Words: ],meta.keywords_en_list,"; ")
  }
  let chapters=nodes(slots.body)
  if chapters.any(root) or "abstract" in slots{
    let tr=g("toc_en").split("|")
    let smart=[图表清单]
    let keys=(cn-short,[ABSTRACT],smart,[注释表],[参考文献],results,[致　谢],[作者简介])
    let en-keys=([Abstract (In Chinese)],[Abstract (In English)],[Figure and Table Lists],[Abbreviations],
      [References],[Research Results While Pursuing the Degree],[Acknowledgements],[Resume])
    let contents(english)=context {
      let i=0
      set text(font:if english{latin-serif+zh-serif}else{face})
      set par(first-line-indent:0pt,spacing:0pt,leading:4pt)
      for h in query(heading).filter(h=>h.outlined and h.level<=3){
        let k=keys.position(x=>x==h.body)
        let title=if k!=none{if english{en-keys.at(k)}else if k==0{[摘要]}else if k==6{[致谢]}else{h.body}}
        else{
          let trans=tr.at(i,default:"")
          i+=1
          if english and trans!=""{trans}else{h.body}
        }
        let pos=counter(heading).at(h.location())
        let pre=if h.numbering==none{[]}else if english and h.numbering==chapter{
          if h.level==1{[Chapter #pos.first(). ]}else{[#numbering("1.1",..pos) ]}
        }else{[#numbering(h.numbering,..pos) ]}
        block(above:6pt,link(h.location(),pad(left:(h.level - 1)*24pt,
          text(size:if h.level==1{14pt}else{12pt},[#pre#title #box(width:1fr,repeat[.]) #folio(h.location())]))))
      }
    }
    section([目　录],contents(false),track:false)
    section([Contents],contents(true),track:false)
    if sw("make_catalogs"){
      section(smart,{
        show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[#split-caption(it.body()).first() #box(width:1fr,it.fill) #context folio(it.element.location())]))
        outline(title:none,target:figure.where(kind:image))
        outline(title:none,target:figure.where(kind:table))
      })
    }
  }
  if "symbols" in slots{section([注释表],slots.symbols)}
  [#metadata(none)<ouc-before-body>]
  pagebreak(to:"odd",weak:true)
  set page(..sheet,header:header,header-ascent:5.95mm,footer:foot,footer-descent:14.3mm,numbering:none)
  counter(page).update(1)
  [#metadata(none)<ouc-body>]
  set figure.caption(separator:h(.5em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt)
  show figure.caption:it=>{
    let (cn,en)=split-caption(it.body)
    if en==none or it.numbering==none{it}
    else{context {
      let n=it.counter.display(it.numbering)
      let table-cap=it.kind==table
      let zh=if table-cap{"表"}else{"图"}
      let english=if table-cap{"Tab."}else{"Fig."}
      cen([#zh #n#h(.5em)#cn],n:10.5pt,f:face)
      cen([#english #n#h(.5em)#en],n:10.5pt,f:face)
    }}
  }
  show figure.where(kind:image):set figure(supplement:if eng{[Fig.]}else{[图]})
  show figure.where(kind:table):set figure(supplement:if eng{[Tab.]}else{[表]})
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let repeat=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{block(width:100%,inset:(bottom:5pt),{
          cen([#(if eng{[Tab.]}else{[续表]}) #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))#(if eng{[ (continued)]})],n:10.5pt,f:face)
        })})
        table(columns:(1fr,)*n,table.header(repeat,table.hline(stroke:1.5pt),..h.children,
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
    if appendix and not xs.any(root){new();reset();j=1;heading(ap-title("A",[]),numbering:none)}
    for x in xs{
      if root(x){
        new();reset();j+=1
        if appendix{
          let h=heading(ap-title(numbering("A",j),x.body),numbering:none)
          let tag=x.at("label",default:none)
          if tag==none{h}else{[#h#tag]}
          counter(heading).update((j,0))
        }else{x}
      }else{
        let k=calc.max(1,j)
        let pat=if appendix{"A-1"}else{"1-1"}
        set heading(numbering:if appendix{(..xs)=>numbering("A.1",..xs.pos())}else{chapter})
        set figure(numbering:i=>numbering(pat,k,i))
        set math.equation(numbering:i=>[（#numbering(pat,k,i)）])
        x
      }
    }
  }
  series(chapters)
  if slots.bibliography!=none and slots.bibliography!=[]{
    section([参考文献],{
      let entries=slots.bib_entries
      render-bib(slots.at("bib_manual",default:none),size:10.5pt,leading:9.5pt,entry-spacing:0pt)
      if entries.len()>0{render-bib(oni-bib-default(mode:"hanging",entries:entries),size:10.5pt,
        leading:9.5pt,entry-spacing:0pt,hanging-indent:2em)}
    })
  }
  if "appendix" in slots{let xs=nodes(slots.appendix);let k=xs.position(root)
    if k==none{series(xs,appendix:true)}else{
      let last=xs.slice(0,k).enumerate().filter(((_,x))=>x not in ([],[ ]) and x.func()!=parbreak).map(x=>x.first()).last(default:none);let at=if last!=none and xs.at(last).func()==(context []).func(){last}else{k}
      series(xs.slice(at,k)+(xs.at(k),)+xs.slice(0,at)+xs.slice(k+1),appendix:true)}}
  if blind and g("review_results")!=""{
    section(results,{
      let entries=g("review_results").split(";").map(x=>x.split("|"));let groups=entries.map(x=>x.first()).dedup()
      for (i,group) in groups.enumerate(){
        heading([#numbering("一",i+1)、#group],level:2,outlined:false,numbering:none)
        for entry in entries.filter(x=>x.first()==group){
          par(entry.slice(1,calc.min(4,entry.len())).filter(x=>x!="").join("，"))
        }
      }
    })
  }else if not blind and "publications" in slots{
    section(results,{
      counter(heading).update((0,0))
      set heading(numbering:(..p)=>[ #numbering("一",p.pos().last())、])
      show heading:set heading(outlined:false)
      let highlight=names.fold((c=>c),(previous,name)=>c=>{
        show name: it=>strong(it)
        previous(c)
      })
      highlight(slots.publications)
    })
  }
  if not blind and "acknowledgements" in slots{section([致　谢],slots.acknowledgements)}
  if not blind and "biography" in slots{section([作者简介],slots.biography)}
}
