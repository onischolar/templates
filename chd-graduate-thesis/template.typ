#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let blind=meta.is_blind
  let p(k)=if blind{""}else{g(k)}
  let phd=g("doctor")==true
  let prof=not phd and g("professional")==true
  let degree=if phd{"博士"}else{"硕士"}
  let c-title=if prof{[专业硕士学位论文]}else{[#(degree)学位论文]}
  let au=if blind{()}else{meta.authors.map(a=>a.name)}
  let face=latin-serif+zh-serif
  let sans=latin-serif.slice(0,-2)+zh-sans
  let spec=(paper:"a4",margin:(y:25mm,left:30mm,right:20mm))
  let new()=pagebreak(weak:true)
  let new-chapter()=new()
  let nodes(x)=if x.func()==[].func(){x.children}else{(x,)}
  let is-chapter(x)=x.func()==heading and x.depth==1
  let clean(c)=page(..spec,header:none,footer:none,numbering:none,c)
  let verso()=if g("print_duplex")==true{clean([])}
  let cen(c,n:12pt,f:face,w:"regular")=align(center,{
    set par(first-line-indent:0pt,leading:5pt,spacing:0pt,justify:false)
    text([#c],font:f,size:n,weight:w)
  })
  let under(c)=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt),cen(c,n:14pt,w:"bold"))
  let date-rs=if prof{[专业学位类别及领域名称]}else{[学科专业名称]}
  let fields=((([导师姓名职称],(p("advisor"),p("advisor_title")).filter(v=>v!="").join(" ")),),
    (([申请学位类别],g("degree_name")),(date-rs,g("major"))),
    (([论文提交日期],p("submitted")),([论文答辩日期],p("defended"))),
    (([学位授予单位],[长安大学]),))
  show:oni-academic-defaults
  set document(title:meta.title,author:au)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),spacing:0pt,leading:6pt,justify:true)
  clean({
    set par(first-line-indent:0pt,justify:false)
    grid(columns:(1fr,1fr),align:(left,right),[分类号：#g("classification")],[#g("confidentiality")])
    if not blind and g("student_id")!=""{[10710-#g("student_id")]}
    v(36mm);cen(c-title,n:34pt,f:sans,w:"bold")
    v(13mm);cen(meta.title,n:22pt,f:sans,w:"bold")
    v(9mm);cen(au.join("、"),n:16pt,w:"bold")
    v(24mm)
    for row in fields{
      grid(columns:if row.len()==1{(32mm,1fr)}else{(32mm,1fr,32mm,1fr)},column-gutter:5pt,
        ..row.map(((key,value))=>(text(key,size:12pt,weight:"bold"),under(value))).flatten());v(9pt)
    }
  });verso()
  clean({
    set text(font:latin-serif,lang:"en")
    v(44mm);cen(g("title_en"),n:18pt,f:latin-serif,w:"bold")
    v(19mm);cen(if phd{[A Dissertation Submitted for the Degree of Doctor]}else{[A Thesis Submitted for the Degree of Master]},n:14pt,f:latin-serif)
    v(23mm);cen([Candidate: #p("author_en")],n:15pt,f:latin-serif)
    v(10mm);cen([Supervisor: #p("advisor_en")],n:15pt,f:latin-serif)
    v(21mm);cen([Chang’an University, Xi’an, China],n:15pt,f:latin-serif)
  });verso()
  if not blind{
    if g("statement_pdf")!=""{oni-embed-pdf-pages(g("statement_pdf"),pages:(1,))}
    else{clean({
      let sig(k)=align(right,[#k：#h(27mm)年　月　日])
      cen([论文独创性声明],n:18pt,f:sans,w:"bold");v(24pt)
      [本人声明：本人所呈交的学位论文是在导师的指导下，独立进行研究工作所取得的成果。除论文中已经注明引用的内容外，对论文的研究做出重要贡献的个人和集体，均已在文中以明确方式标明。本论文中不包含任何未加明确注明的其他个人或集体已经公开发表的成果。]
      parbreak();[本声明的法律责任由本人承担。]
      v(24pt);sig("论文作者签名");v(42pt)
      cen([论文知识产权权属声明],n:18pt,f:sans,w:"bold");v(24pt)
      [本人在导师指导下所完成的论文及相关的职务作品，知识产权归属学校。学校享有以任何方式发表、复制、公开阅览、借阅以及申请专利等权利。本人离校后发表或使用学位论文或与该论文直接相关的学术论文或成果时，署名单位仍然为长安大学。]
      parbreak();[（涉密论文在解密后应遵守此规定）]
      v(24pt);sig("论文作者签名");v(13pt);sig("导 师 签 名")
    })};verso()
    if g("committee_pdf")!=""{oni-embed-pdf-pages(g("committee_pdf"),pages:(1,));verso()}
    else if "committee" in slots{clean({cen([答辩委员会名单],n:18pt,f:sans,w:"bold");v(21pt);slots.committee});verso()}
  }
  let num(..qs)={
    let q=qs.pos();let n=q.last()
    if g("humanities")==true{
      if q.len()==1{[#numbering("一",n)、]}
      else if q.len()==2{[（#numbering("一",n)）]}
      else if q.len()==3{[#(n)、]}
      else{[(#n)]}
    }else if q.len()==1{[第#numbering("一",n)章　]}else{numbering("1.1",..q)}
  }
  set heading(numbering:num)
  show heading:it=>{
    let l=it.level;let n=(16pt,14pt,12pt,12pt).at(l - 1,default:12pt)
    set text(font:if it.body==[Abstract]{latin-serif}else{sans},size:n,weight:"bold")
    set par(first-line-indent:0pt,justify:false,leading:4pt)
    align(if l==1{center}else{left},block(above:n/2,below:n/2,sticky:true,it))
  }
  let sec(t,c,list:true)={new();heading(t,numbering:none,outlined:list);c}
  let foot(pat)=context cen(counter(page).display(pat),n:10.5pt)
  let mark-for(loc)={
    let m=query(<chd-grad-main>).at(0,default:none)
    if m!=none and loc.page()>=m.location().page(){"1"}else{"i"}
  }
  show outline.entry:it=>link(it.element.location(),it.indented(it.prefix(),[
    #text(it.body(),font:if it.level==1 and it.element.func()==heading{sans}else{face},size:12pt)
    #h(.25em)#box(width:1fr,repeat([…]))#h(.25em)#context numbering(mark-for(it.element.location()),..counter(page).at(it.element.location()))
  ]))
  let kw(k,x,f,sep)=if x.len()>0{v(18pt);block({
    set par(first-line-indent:0pt);[#text(k,font:f,weight:"bold")#x.join(sep)]
  })}
  set page(..spec,header:none,footer:foot("i"),footer-descent:6mm,numbering:none)
  set par(first-line-indent:(amount:2em,all:true),spacing:6pt,leading:6pt,justify:true)
  counter(page).update(1)
  if "abstract" in slots{sec([摘　要],{slots.abstract;kw("关键词：",meta.keywords_list,sans,"，")},list:false)}
  if "abstract-en" in slots{sec([Abstract],{set text(font:latin-serif,lang:"en");slots.at("abstract-en")
    kw("Key words: ",meta.keywords_en_list,latin-serif,", ")
  },list:false)}
  let body=nodes(slots.body)
  if body.any(is-chapter){
    new();cen([目　录],n:18pt,f:sans,w:"bold");v(13pt);outline(title:none,depth:3,indent:2em)
    if g("indexes")==true{
      sec([插图清单],outline(title:none,target:figure.where(kind:image)),list:false)
      sec([表格清单],outline(title:none,target:figure.where(kind:table)),list:false)
    }
  }
  if "symbols" in slots{sec([主要符号表],slots.symbols,list:false)}
  new()
  let header=context{
    let c=query(heading.where(level:1)).filter(h=>h.location().page()<=here().page()).at(-1,default:none)
    let t=if calc.even(counter(page).get().first()){[长安大学#(degree)学位论文]}
      else if c==none{[]}else if c.numbering==none{c.body}
      else{[#numbering(c.numbering,..counter(heading).at(c.location()))#c.body]}
    cen(t,n:10.5pt);v(2pt);line(length:100%,stroke:.5pt)
  }
  set page(..spec,header:header,header-ascent:6mm,footer:foot("1"),footer-descent:6mm,numbering:none)
  counter(page).update(1);[#metadata(none)<chd-grad-main>];counter(heading).update(0)
  set footnote(numbering:n=>if n < 21{str.from-unicode(0x245f+n)}else{str(n)})
  set figure.caption(separator:h(1em))
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>{
    show table:it=>{
      let h=it.children.at(0,default:none)
      if h!=none and h.func()==table.header and not it.children.any(k=>k.func()==table.hline){
        let n=h.children.len()
        let r=table.cell(colspan:n,inset:0pt,context if here().page()>f.location().page() and f.numbering!=none{
          block(above:0pt,below:0pt,inset:(bottom:6pt),cen([表 #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location())) #f.caption.body（续）],n:10.5pt,w:"bold"))
        })
        table(columns:(1fr,)*n,table.header(r,table.hline(stroke:1.5pt),..h.children,table.hline(stroke:1pt)),..it.children.slice(1),table.hline(stroke:1.5pt))
      }else{it}
    }
    f
  }
  set table(stroke:none,align:center+horizon,inset:(x:4pt,y:4pt))
  show table:set text(font:face,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],number-align:right)
  show math.equation:set par(leading:0pt)
  show footnote.entry:set text(font:face,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt)
  let restart()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let spread(items,app:false)={
    let k=0
    if app and not items.any(is-chapter){new();restart();k=1;heading([附录 A],numbering:none)}
    let first=if app{items.position(is-chapter)}else{none}
    for (idx,x) in items.enumerate(){
      if first!=none and idx < first{continue}
      if is-chapter(x){
        new-chapter();restart()
        if app{
          k+=1
          let prefix=if idx==first{items.slice(0,idx)}else{()}
          if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
          let h=heading([附录 #numbering("A",k)　#x.body],numbering:none)
          let a=x.at("label",default:none)
          if a==none{h}else{[#h#a]}
          {set figure(numbering:n=>numbering("A1",k,n));set math.equation(numbering:n=>[(#numbering("A1",k,n))]);prefix.join()}
        }else if x.body in ([结论],[结论与展望],[结论与建议],[总结与展望]){
          let h=heading(x.body,numbering:none)
          let a=x.at("label",default:none)
          if a==none{h}else{[#h#a]}
        }else{k+=1;x}
      }else{
        let j=calc.max(1,k)
        set figure(numbering:n=>numbering(if app{"A1"}else{"1.1"},j,n))
        set math.equation(numbering:n=>[(#numbering(if app{"A1"}else{"1.1"},j,n))])
        x
      }
    }
  }
  spread(body)
  if slots.bibliography!=none and slots.bibliography!=[]{sec([参考文献],render-bib(slots.bibliography,size:10.5pt,leading:6pt,entry-spacing:0pt))}
  if "appendix" in slots{spread(nodes(slots.appendix),app:true)}
  if not blind and "publications" in slots{sec([攻读学位期间取得的研究成果],slots.publications)}
  if not blind and "acknowledgements" in slots{sec([致　谢],slots.acknowledgements)}
  if not blind and g("spine")==true{
    let vertical(x,max)={
      let a=x.clusters()
      let cols=range(0,a.len(),step:max).map(i=>stack(dir:ttb,spacing:1.5pt,
        ..a.slice(i,calc.min(i+max,a.len())).map(c=>text(c,font:face,size:10.5pt))))
      if cols.len()>0{align(center,grid(columns:(auto,)*cols.len(),column-gutter:2pt,..cols))}
    }
    page(paper:"a4",margin:(y:50mm,x:30mm),header:none,footer:none,numbering:none,{set par(spacing:0pt);
      vertical(meta.title,22);v(1fr);vertical(degree+"学位论文",10);v(1fr);vertical(au.join(" "),10)
    })
  }
}
